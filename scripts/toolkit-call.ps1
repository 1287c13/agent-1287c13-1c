param(
	[string]$Tool = 'execute_query',
	[string]$CodeFile = '',
	[string]$QueryFile = '',
	[string]$ArgsFile = '',
	[int]$Port = 6003,
	[int]$TimeoutSec = 300,
	[string]$Out = ''
)
# Вызов инструмента обработки 1C MCP Toolkit по REST-зеркалу.
# REST - рабочий канал, когда сервер поднят после старта VS Code и Cline инструменты
# не регистрирует. Тело отправляется БАЙТАМИ UTF-8: Invoke-WebRequest со строкой в
# -Body кодирует ASCII, и кириллица уходит в "???????" (см. .clinerules\40-lessons.md, п.3).
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }
$uri = "http://127.0.0.1:$Port/api/$Tool"

function Read-Utf8([string]$path) {
	return [string](Get-Content -Path $path -Raw -Encoding UTF8)
}

$args_ = [ordered]@{}
if ($ArgsFile -ne '') {
	$body = Read-Utf8 $ArgsFile
}
else {
	if ($CodeFile -ne '') { $args_['code'] = Read-Utf8 $CodeFile }
	if ($QueryFile -ne '') { $args_['query'] = Read-Utf8 $QueryFile }
	$body = ($args_ | ConvertTo-Json -Compress)
}
$bytes = [Text.Encoding]::UTF8.GetBytes($body)

try {
	$r = Invoke-WebRequest -Uri $uri -Method Post -Body $bytes `
		-ContentType 'application/json; charset=utf-8' -UseBasicParsing -TimeoutSec $TimeoutSec
	$text = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray())
	$code = $r.StatusCode
}
catch {
	$resp = $_.Exception.Response
	$code = if ($resp) { [int]$resp.StatusCode } else { -1 }
	$text = $_.Exception.Message
	# Тело отказа несет причину ("Операция запрещена: ..."), поэтому читаем его:
	# без этого 403 выглядит одинаково для любого запрета.
	try {
		if ($resp -and $resp.GetResponseStream) {
			$reader = New-Object System.IO.StreamReader($resp.GetResponseStream(), [Text.Encoding]::UTF8)
			$body = $reader.ReadToEnd()
			$reader.Close()
			if ($body) { $text = $body }
		}
		elseif ($_.ErrorDetails -and $_.ErrorDetails.Message) {
			$text = $_.ErrorDetails.Message
		}
	} catch { }
}

$parsed = $null
try { $parsed = $text | ConvertFrom-Json } catch { $parsed = $null }
$ok = ($parsed -and $parsed.success -eq $true)

# Причина отказа печатается ВСЕГДА, в том числе с -Out: иначе агент видит только
# "success=false", а текст ошибки лежит в файле, который он не открыл.
# Тело отказа - поле error (запрет записи, неверный реквизит), поле data (ошибка BSL)
# либо не-JSON строка (404, обрыв соединения).
$reason = ''
if (-not $ok) {
	if ($parsed -and $parsed.error) { $reason = [string]$parsed.error }
	elseif ($parsed -and $parsed.data) { $reason = [string]$parsed.data }
	else { $reason = [string]$text }
	$reason = ($reason -replace '\s+', ' ').Trim()
	if ($reason.Length -gt 700) { $reason = $reason.Substring(0, 700) + ' ...' }
}

if ($Out -ne '') {
	[IO.File]::WriteAllText($Out, $text, (New-Object System.Text.UTF8Encoding($false)))
	Write-Output ("http=" + $code + " success=" + $ok + " -> " + $Out)
	if (-not $ok) { Write-Output ("ОТКАЗ: " + $reason) }
}
else {
	Write-Output ("http=" + $code + " success=" + $ok)
	Write-Output $text
}
if (-not $ok) { exit 1 }
