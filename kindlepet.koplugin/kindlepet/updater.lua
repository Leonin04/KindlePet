local Updater = {}

local REPO_OWNER = "Leonin04"
local REPO_NAME = "KindlePet"
local ASSET_NAME = "kindlepet.koplugin.zip"
local LATEST_API_URL = string.format("https://api.github.com/repos/%s/%s/releases/latest", REPO_OWNER, REPO_NAME)

local ALLOWED_HOSTS = {
    ["api.github.com"] = true,
    ["github.com"] = true,
    ["objects.githubusercontent.com"] = true,
    ["release-assets.githubusercontent.com"] = true,
    ["codeload.github.com"] = true,
}

local MAX_REDIRECTS = 5
local HTTP_TIMEOUT = 15
local DOWNLOAD_TIMEOUT = 45

local function stripTrailingSlash(path)
    if type(path) ~= "string" then
        return ""
    end
    return (path:gsub("/+$", ""))
end

local function normalizeDir(path)
    local clean = stripTrailingSlash(path)
    if clean == "" then
        return ""
    end
    return clean .. "/"
end

function Updater.getCurrentVersion(plugin_dir)
    local meta_path = normalizeDir(plugin_dir) .. "_meta.lua"
    local ok, meta = pcall(dofile, meta_path)
    if ok and type(meta) == "table" and type(meta.version) == "string" and meta.version ~= "" then
        return meta.version
    end
    return "0.0.0"
end

function Updater.parseVersion(v)
    if type(v) ~= "string" then
        return { 0, 0, 0 }
    end
    local clean = v:gsub("^%s*[vV]", "")
    local a, b, c = clean:match("^(%d+)%.(%d+)%.(%d+)")
    if a then
        return { tonumber(a) or 0, tonumber(b) or 0, tonumber(c) or 0 }
    end
    a, b = clean:match("^(%d+)%.(%d+)")
    if a then
        return { tonumber(a) or 0, tonumber(b) or 0, 0 }
    end
    a = clean:match("^(%d+)")
    if a then
        return { tonumber(a) or 0, 0, 0 }
    end
    return { 0, 0, 0 }
end

function Updater.compareVersions(a, b)
    local va = Updater.parseVersion(a)
    local vb = Updater.parseVersion(b)
    for i = 1, 3 do
        if va[i] > vb[i] then
            return 1
        elseif va[i] < vb[i] then
            return -1
        end
    end
    return 0
end

function Updater.isAllowedUrl(url)
    if type(url) ~= "string" then
        return false
    end
    local host = url:match("^https://([^/:?#]+)")
    if not host then
        return false
    end
    return ALLOWED_HOSTS[host:lower()] == true
end

function Updater.isSafeRelPath(path)
    if type(path) ~= "string" or path == "" then
        return false
    end
    if path:sub(1, 1) == "/" or path:find("\\", 1, true) then
        return false
    end
    for segment in path:gmatch("[^/]+") do
        if segment == ".." then
            return false
        end
    end
    return true
end

function Updater.findZipAssetUrl(release_tbl)
    if type(release_tbl) ~= "table" or type(release_tbl.assets) ~= "table" then
        return nil
    end
    local fallback_url = nil
    for _, asset in ipairs(release_tbl.assets) do
        if type(asset) == "table" and type(asset.name) == "string" and type(asset.browser_download_url) == "string" then
            local url = asset.browser_download_url
            if Updater.isAllowedUrl(url) then
                if asset.name == ASSET_NAME then
                    return url
                end
                local lower = asset.name:lower()
                if not fallback_url and lower:find("kindlepet", 1, true) and lower:sub(-4) == ".zip" then
                    fallback_url = url
                end
            end
        end
    end
    return fallback_url
end

local function httpsRequest(url, make_sink, headers, timeout_s)
    if not Updater.isAllowedUrl(url) then
        return nil, "disallowed_url"
    end
    local ok_https, https = pcall(require, "ssl.https")
    if not ok_https or not https then
        return nil, "no_ssl"
    end
    local ok_su, socketutil = pcall(require, "socketutil")
    local cur_url = url
    for _ = 0, MAX_REDIRECTS do
        if not Updater.isAllowedUrl(cur_url) then
            return nil, "disallowed_redirect"
        end
        local sink, cleanup_or_err = make_sink()
        if not sink then
            return nil, tostring(cleanup_or_err or "sink_error")
        end
        local req_headers = {
            ["User-Agent"] = "KindlePet-KOReader",
        }
        if type(headers) == "table" then
            for k, v in pairs(headers) do
                req_headers[k] = v
            end
        end
        if ok_su and socketutil and type(socketutil.set_timeout) == "function" then
            socketutil:set_timeout(timeout_s or HTTP_TIMEOUT)
        end
        local ok_req, res, code, resp_headers = pcall(https.request, {
            url = cur_url,
            method = "GET",
            redirect = false,
            headers = req_headers,
            sink = sink,
        })
        if ok_su and socketutil and type(socketutil.reset_timeout) == "function" then
            socketutil:reset_timeout()
        end
        if type(cleanup_or_err) == "function" then
            pcall(cleanup_or_err)
        end
        if not ok_req then
            return nil, tostring(res)
        end
        local num_code = tonumber(code)
        if num_code == 301 or num_code == 302 or num_code == 303 or num_code == 307 or num_code == 308 then
            local loc = nil
            if type(resp_headers) == "table" then
                loc = resp_headers["location"] or resp_headers["Location"]
            end
            if not loc or loc == "" then
                return nil, "redirect_missing_location"
            end
            cur_url = loc
        else
            return num_code, res
        end
    end
    return nil, "too_many_redirects"
end

function Updater.checkLatest(plugin_dir)
    local ltn12 = require("ltn12")
    local ok_json, rapidjson = pcall(require, "rapidjson")
    if not ok_json or not rapidjson then
        return { ok = false, err = "no_json" }
    end

    local chunks = {}
    local code, req_err = httpsRequest(
        LATEST_API_URL,
        function()
            chunks = {}
            return ltn12.sink.table(chunks)
        end,
        { ["Accept"] = "application/vnd.github+json" },
        HTTP_TIMEOUT
    )
    if code ~= 200 then
        return { ok = false, err = code and ("http_" .. tostring(code)) or tostring(req_err or "network_error") }
    end

    local body = table.concat(chunks)
    local ok_dec, data = pcall(rapidjson.decode, body)
    if not ok_dec or type(data) ~= "table" or type(data.tag_name) ~= "string" then
        return { ok = false, err = "invalid_json" }
    end

    local current_version = Updater.getCurrentVersion(plugin_dir)
    local latest_version = data.tag_name:gsub("^%s*[vV]", "")
    local has_update = Updater.compareVersions(latest_version, current_version) > 0
    local download_url = Updater.findZipAssetUrl(data)
    return {
        ok = true,
        current_version = current_version,
        latest_version = latest_version,
        has_update = has_update and (download_url ~= nil),
        download_url = download_url,
    }
end

local function fileExists(path)
    local lfs = require("libs/libkoreader-lfs")
    return lfs.attributes(path, "mode") == "file"
end

local function dirExists(path)
    local lfs = require("libs/libkoreader-lfs")
    return lfs.attributes(path, "mode") == "directory"
end

local function cleanupDir(path)
    if not path or path == "" then
        return
    end
    local ok_fu, ffiUtil = pcall(require, "ffi/util")
    if ok_fu and ffiUtil and type(ffiUtil.purgeDir) == "function" then
        pcall(ffiUtil.purgeDir, path)
    end
end

local function extractZipArchive(zip_path, extract_root)
    local ok_ar, Archive = pcall(require, "ffi/archiver")
    if not ok_ar or not Archive or not Archive.Reader then
        return false, "no_archiver"
    end
    local util = require("util")
    local reader = Archive.Reader:new()
    if not reader:open(zip_path) then
        return false, reader.err or "archive_open_failed"
    end

    for entry in reader:iterate() do
        if entry.path and entry.path ~= "" then
            if not Updater.isSafeRelPath(entry.path) then
                reader:close()
                return false, "unsafe_archive_path"
            end
            local dest = extract_root .. "/" .. entry.path
            if entry.mode == "directory" then
                util.makePath(dest)
            elseif entry.mode == "file" then
                local parent = dest:match("^(.*)/[^/]+$")
                if parent and parent ~= "" then
                    util.makePath(parent)
                end
                local ok_ex = reader:extractToPath(entry.index, dest)
                if not ok_ex then
                    local err = reader.err or "extract_failed"
                    reader:close()
                    return false, err
                end
            end
        end
    end

    reader:close()
    return true
end

function Updater.downloadAndInstall(plugin_dir, download_url)
    if not Updater.isAllowedUrl(download_url) then
        return { ok = false, err = "disallowed_url" }
    end

    local lfs = require("libs/libkoreader-lfs")
    local ltn12 = require("ltn12")
    local util = require("util")

    local clean_dir = stripTrailingSlash(plugin_dir)
    if clean_dir == "" then
        return { ok = false, err = "invalid_plugin_dir" }
    end
    if lfs.symlinkattributes(clean_dir, "mode") == "link" then
        return { ok = false, err = "dev_symlink" }
    end

    local parent_dir = clean_dir:match("^(.*)/[^/]+$")
    if not parent_dir or parent_dir == "" then
        return { ok = false, err = "invalid_plugin_dir" }
    end

    local tmp_dir = parent_dir .. "/.kindlepet_update_tmp"
    local backup_dir = parent_dir .. "/.kindlepet_update_backup"
    local zip_path = tmp_dir .. "/update.zip"
    local extract_root = tmp_dir .. "/extracted"

    cleanupDir(tmp_dir)
    cleanupDir(backup_dir)
    util.makePath(extract_root)

    local code, req_err = httpsRequest(download_url, function()
        local out_f, open_err = io.open(zip_path, "wb")
        if not out_f then
            return nil, tostring(open_err or "cannot_write_tmp")
        end
        return ltn12.sink.file(out_f), function()
            pcall(out_f.close, out_f)
        end
    end, nil, DOWNLOAD_TIMEOUT)
    if code ~= 200 then
        cleanupDir(tmp_dir)
        return { ok = false, err = code and ("http_" .. tostring(code)) or tostring(req_err or "download_failed") }
    end

    local ok_ex, ex_err = extractZipArchive(zip_path, extract_root)
    if not ok_ex then
        cleanupDir(tmp_dir)
        return { ok = false, err = ex_err or "extract_failed" }
    end

    local new_plugin_dir = extract_root .. "/kindlepet.koplugin"
    if not (dirExists(new_plugin_dir) and fileExists(new_plugin_dir .. "/_meta.lua") and fileExists(new_plugin_dir .. "/main.lua")) then
        cleanupDir(tmp_dir)
        return { ok = false, err = "invalid_package" }
    end

    local moved_old, move_old_err = os.rename(clean_dir, backup_dir)
    if not moved_old then
        cleanupDir(tmp_dir)
        return { ok = false, err = tostring(move_old_err or "backup_failed") }
    end

    local moved_new, move_new_err = os.rename(new_plugin_dir, clean_dir)
    if not moved_new then
        os.rename(backup_dir, clean_dir)
        cleanupDir(tmp_dir)
        return { ok = false, err = tostring(move_new_err or "install_failed") }
    end

    cleanupDir(backup_dir)
    cleanupDir(tmp_dir)
    return { ok = true }
end

return Updater
