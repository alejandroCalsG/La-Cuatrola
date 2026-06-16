$path1 = "C:\Users\Usuario\.gemini\antigravity\brain\ac03d1ac-8592-44a5-a774-4cfe92b9cf5c\memoria_cap1_2_3.md"
$path2 = "C:\Users\Usuario\.gemini\antigravity\brain\ac03d1ac-8592-44a5-a774-4cfe92b9cf5c\memoria_cap4.md"
$path3 = "C:\Users\Usuario\.gemini\antigravity\brain\ac03d1ac-8592-44a5-a774-4cfe92b9cf5c\memoria_cap5_al_9.md"

$c1 = [System.IO.File]::ReadAllText($path1, [System.Text.Encoding]::UTF8)
$c2 = [System.IO.File]::ReadAllText($path2, [System.Text.Encoding]::UTF8)
$c3 = [System.IO.File]::ReadAllText($path3, [System.Text.Encoding]::UTF8)

$c1 = $c1 -replace '\*\[Fin del Capítulo 3 — Los capítulos 4, 5, 6, 7, 8 y 9 se redactarán progresivamente en las siguientes fases\.\]\*', ''
$c2 = $c2 -replace '\*\[Fin del Capítulo 4 — Los capítulos 5, 6, 7, 8 y 9 se redactarán en las fases siguientes\.\]\*', ''

$out = "C:\Users\Usuario\.gemini\antigravity\scratch\la_cuatrola\Memoria_La_Cuatrola_Completa.md"
$final = $c1 + "`r`n`r`n" + $c2 + "`r`n`r`n" + $c3

[System.IO.File]::WriteAllText($out, $final, [System.Text.Encoding]::UTF8)
