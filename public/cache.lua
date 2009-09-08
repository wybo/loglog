-- Common function, used for setting headers and sending content
function set_for_send (postfix, header_table)
  file = lighty.env["physical.doc-root"] .. lighty.env["request.uri"] .. postfix
  if lighty.stat(file) then
    for k,v in pairs(header_table) do lighty.header[k] = v end
    lighty.content = { { filename = file } }
    return 200
  else
    return lighty.RESTART_REQUEST
  end
end 

-- Look for cached index.html
if ( lighty.env["request.uri"] == nil or lighty.env["request.uri"] == "/") then
  return set_for_send("/index.html", {["Content-Type"] = "text/html"})
-- Llcorners pngs, use inline disposition
elseif ( string.find(lighty.env["request.uri"], ".*\.png$") ) then
  return set_for_send("", {["Content-Type"] = "image/png", ["Content-Disposition"] = "inline"})
-- Atom feeds
elseif ( string.find(lighty.env["request.uri"], ".*\.atom$") ) then
  return set_for_send("", {["Content-Type"] = "application/atom+xml"})
-- Misc html pages
else
  return set_for_send(".html", {["Content-Type"] = "text/html"})
end
