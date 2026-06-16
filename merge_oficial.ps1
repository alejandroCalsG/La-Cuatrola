$path1 = "C:\Users\Usuario\.gemini\antigravity\scratch\la_cuatrola\memoria_part1.md"
$path2 = "C:\Users\Usuario\.gemini\antigravity\scratch\la_cuatrola\memoria_part2.md"
$path3 = "C:\Users\Usuario\.gemini\antigravity\scratch\la_cuatrola\memoria_part3.md"

$c1 = [System.IO.File]::ReadAllText($path1, [System.Text.Encoding]::UTF8)
$c2 = [System.IO.File]::ReadAllText($path2, [System.Text.Encoding]::UTF8)
$c3 = [System.IO.File]::ReadAllText($path3, [System.Text.Encoding]::UTF8)

$out = "C:\Users\Usuario\.gemini\antigravity\scratch\la_cuatrola\Memoria_Oficial.md"
$final = $c1 + "`r`n`r`n" + $c2 + "`r`n`r`n" + $c3

[System.IO.File]::WriteAllText($out, $final, [System.Text.Encoding]::UTF8)
