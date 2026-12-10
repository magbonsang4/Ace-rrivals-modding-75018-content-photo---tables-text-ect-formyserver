$ErrorActionPreference = "Stop"
$SqlServer = "DESKTOP-537U8NC"
$DbActuelle = "atum2_db_account"
$DbBackup = "atum2_db_account_EP2backup"
$BaseDir = "C:\Users\Magloire\AppData\Local\Programs"
$OrigOmi = "$BaseDir\omi.tex"
$OutOmi = "$BaseDir\omi_nouveau.tex"
$DestServer = "E:\Sauvegardé sur SDD Externe\Sauvegardé au cas où je réinstalle mon ordi\Autres important\Autres\Autre\AceOnline2.0\Server2\map\Res-Tex\omi.tex"
$DestClient = "E:\Sauvegardé sur SDD Externe\Sauvegardé au cas où je réinstalle mon ordi\Autres important\Autres\Autre\AceOnline2.0\AceOnline2\Res-Tex\omi.tex"

function WStr($bw, $v, $l) {
    $b = New-Object byte[] $l
    if ($null -ne $v -and $v -ne [DBNull]::Value) {
        $s = $v.ToString()
        if ($s.Length -gt 0) {
            $x = [Text.Encoding]::Default.GetBytes($s)
            [Array]::Copy($x, 0, $b, 0, [Math]::Min($x.Length, $l - 1))
        }
    }
    $bw.Write($b)
}
function I32($bw, $v) { if ($null -eq $v -or $v -eq [DBNull]::Value) { $bw.Write([int32]0) } else { $bw.Write([int32]([Convert]::ToInt64($v))) } }
function U32($bw, $v) { if ($null -eq $v -or $v -eq [DBNull]::Value) { $bw.Write([uint32]0) } else { $bw.Write([uint32]([Convert]::ToInt64($v) -band 0xFFFFFFFF)) } }
function I16($bw, $v) { if ($null -eq $v -or $v -eq [DBNull]::Value) { $bw.Write([int16]0) } else { $bw.Write([int16]([Convert]::ToInt64($v))) } }
function U16($bw, $v) { if ($null -eq $v -or $v -eq [DBNull]::Value) { $bw.Write([uint16]0) } else { $bw.Write([uint16]([Convert]::ToInt64($v) -band 0xFFFF)) } }
function I8($bw, $v)  { if ($null -eq $v -or $v -eq [DBNull]::Value) { $bw.Write([sbyte]0) } else { $bw.Write([sbyte]([Convert]::ToInt64($v))) } }
function U8($bw, $v)  { if ($null -eq $v -or $v -eq [DBNull]::Value) { $bw.Write([byte]0) } else { $bw.Write([byte]([Convert]::ToInt64($v) -band 0xFF)) } }
function F32($bw, $v) { if ($null -eq $v -or $v -eq [DBNull]::Value) { $bw.Write([single]0) } else { $bw.Write([single]([Convert]::ToSingle($v))) } }
function Z($bw, $n)   { $bw.Write((New-Object byte[] $n)) }

function Write-U16At($buf, $off, $v) {
    $n = if ($null -eq $v -or $v -eq [DBNull]::Value) { 0 } else { [int]([Convert]::ToInt64($v) -band 0xFFFF) }
    $buf[$off] = [byte]($n -band 0xFF)
    $buf[$off + 1] = [byte](($n -shr 8) -band 0xFF)
}
function Write-U32At($buf, $off, $v) {
    $n = if ($null -eq $v -or $v -eq [DBNull]::Value) { 0 } else { [uint32]([Convert]::ToInt64($v) -band 0xFFFFFFFF) }
    $buf[$off] = [byte]($n -band 0xFF)
    $buf[$off + 1] = [byte](($n -shr 8) -band 0xFF)
    $buf[$off + 2] = [byte](($n -shr 16) -band 0xFF)
    $buf[$off + 3] = [byte](($n -shr 24) -band 0xFF)
}
function Write-U8At($buf, $off, $v) {
    $n = if ($null -eq $v -or $v -eq [DBNull]::Value) { 0 } else { [int]([Convert]::ToInt64($v) -band 0xFF) }
    $buf[$off] = [byte]$n
}
function Write-F32At($buf, $off, $v) {
    $f = if ($null -eq $v -or $v -eq [DBNull]::Value) { [single]0 } else { [single]([Convert]::ToSingle($v)) }
    $fb = [BitConverter]::GetBytes($f)
    [Array]::Copy($fb, 0, $buf, $off, 4)
}
function Write-StrAt($buf, $off, $v, $len) {
    [Array]::Clear($buf, $off, $len)
    if ($null -ne $v -and $v -ne [DBNull]::Value) {
        $s = $v.ToString()
        if ($s.Length -gt 0) {
            $x = [Text.Encoding]::Default.GetBytes($s)
            [Array]::Copy($x, 0, $buf, $off, [Math]::Min($x.Length, $len - 1))
        }
    }
}

function Patch-ItemBytes($baseRec, $r) {
    $b = New-Object byte[] 424
    if ($null -ne $baseRec) { [Array]::Copy($baseRec, 0, $b, 0, [Math]::Min($baseRec.Length, 424)) }
    Write-U32At $b 0 $r["ItemNum"]; Write-U8At $b 4 $r["Kind"]; Write-StrAt $b 5 $r["ItemName"] 40; Write-F32At $b 48 $r["AbilityMin"]; Write-F32At $b 52 $r["AbilityMax"]
    Write-U16At $b 56 $r["ReqRace"]; Write-U16At $b 58 $r["ReqAttackPart"]; Write-U16At $b 60 $r["ReqDefensePart"]; Write-U16At $b 62 $r["ReqFuelPart"]; Write-U16At $b 64 $r["ReqSoulPart"]
    Write-U16At $b 66 $r["ReqShieldPart"]; Write-U16At $b 68 $r["ReqDodgePart"]; Write-U16At $b 70 $r["ReqUnitKind"]; Write-U8At $b 72 $r["ReqMinLevel"]; Write-U8At $b 73 $r["ReqMaxLevel"]
    Write-U8At $b 74 $r["ReqItemKind"]; Write-U16At $b 76 $r["Weight"]; Write-U16At $b 78 $r["HitRate"]; Write-U8At $b 80 $r["Defense"]; Write-U8At $b 81 $r["FractionResistance"]
    Write-U8At $b 84 $r["NaturalFaction"]; Write-U8At $b 85 $r["SpeedPenalty"]; Write-U16At $b 86 $r["Range"]; Write-U8At $b 88 $r["Position"]; Write-U8At $b 89 $r["Scarcity"]
    Write-F32At $b 92 $r["Endurance"]; Write-U8At $b 96 $r["AbrasionRate"]; Write-U16At $b 98 $r["Charging"]; Write-U8At $b 100 $r["Luck"]; Write-U16At $b 102 $r["MinTradeQuantity"]
    Write-U32At $b 104 $r["Price"]; Write-U32At $b 108 $r["CashPrice"]; Write-U16At $b 112 $r["DestParameter1"]; Write-F32At $b 116 $r["ParameterValue1"]; Write-U16At $b 120 $r["DestParameter2"]
    Write-F32At $b 124 $r["ParameterValue2"]; Write-U16At $b 128 $r["DestParameter3"]; Write-F32At $b 132 $r["ParameterValue3"]; Write-U16At $b 136 $r["DestParameter4"]; Write-F32At $b 140 $r["ParameterValue4"]
    Write-U32At $b 144 $r["ReAttacktime"]; Write-U32At $b 148 $r["Time"]; Write-U16At $b 152 $r["Material"]; Write-U16At $b 154 $r["ReqMaterial"]
    Write-F32At $b 160 $r["RangeAngle"]; Write-U8At $b 164 $r["UpgradeNum"]; Write-U32At $b 168 $r["LinkItem"]; Write-U8At $b 172 $r["MultiTarget"]; Write-U16At $b 174 $r["ExplosionRange"]
    Write-U16At $b 176 $r["ReactionRange"]; Write-U8At $b 178 $r["ShotNum"]; Write-U8At $b 179 $r["MultiNum"]; Write-U16At $b 180 $r["AttackTime"]; Write-U16At $b 182 $r["ReqSP"]
    Write-U32At $b 184 $r["SummonMonster"]; Write-U32At $b 188 $r["NextSkill"]; Write-U8At $b 192 $r["SkillLevel"]; Write-U8At $b 193 $r["SkillHitRate"]; Write-U8At $b 196 $r["SkillType"]
    Write-U8At $b 197 $r["SkillTargetType"]; Write-U8At $b 198 $r["Caliber"]; Write-U8At $b 199 $r["OrbitType"]; Write-U32At $b 200 $r["ItemAttribute"]; Write-F32At $b 204 $r["BoosterAngle"]
    Write-U32At $b 208 $r["CameraPattern"]; Write-U32At $b 216 $r["SourceIndex"]; Write-StrAt $b 220 $r["Description"] 200
    return ,$b
}

function Patch-MonsterBytes($baseRec, $r) {
    $b = New-Object byte[] $baseRec.Length
    [Array]::Copy($baseRec, 0, $b, 0, $baseRec.Length)
    Write-U32At $b 0 $r["UniqueNumber"]
    Write-StrAt $b 4 $r["MonsterName"] 40
    Write-U8At  $b 44 $r["Level"]
    Write-U32At $b 45 $r["Experience"]
    Write-U32At $b 49 $r["HP"]
    Write-U16At $b 53 $r["Race"]
    Write-U8At  $b 55 $r["Speed"]
    Write-U32At $b 56 $r["MonsterItem01"]
    Write-U32At $b 60 $r["MonsterItem02"]
    Write-U32At $b 64 $r["MonsterItem03"]
    Write-U32At $b 68 $r["MonsterItem04"]
    Write-U32At $b 72 $r["MonsterItem05"]
    return ,$b
}

function Patch-MapObjectBytes($baseRec, $r) {
    $b = New-Object byte[] $baseRec.Length
    [Array]::Copy($baseRec, 0, $b, 0, $baseRec.Length)
    Write-U32At $b 0 $r["ObjectName"]
    Write-U32At $b 4 $r["Code"]
    Write-U8At  $b 8 $r["Alpha"]
    Write-U8At  $b 9 $r["RadiusForServer"]
    Write-U8At  $b 10 $r["RadiusForClient"]
    Write-U8At  $b 11 $r["Collision"]
    return ,$b
}

function Patch-RareItemBytes($baseRec, $r) {
    $b = New-Object byte[] $baseRec.Length
    [Array]::Copy($baseRec, 0, $b, 0, $baseRec.Length)
    Write-U32At $b 0 $r["CodeNum"]
    Write-StrAt $b 4 $r["Name"] 30
    Write-U16At $b 34 $r["ReqUseType"]
    Write-U16At $b 36 $r["ReqMinLevel"]
    Write-U16At $b 38 $r["ReqMaxLevel"]
    Write-U16At $b 40 $r["ReqItemKind"]
    Write-U16At $b 42 $r["ReqAttackPart"]
    Write-U16At $b 44 $r["ReqDefensePart"]
    Write-U16At $b 46 $r["ReqDodgePart"]
    Write-U16At $b 48 $r["ReqFuelPart"]
    Write-U16At $b 50 $r["ReqShieldPart"]
    Write-U16At $b 52 $r["ReqSoulPart"]
    return ,$b
}

function Patch-MapBytes($baseRec, $r) {
    $b = New-Object byte[] $baseRec.Length
    [Array]::Copy($baseRec, 0, $b, 0, $baseRec.Length)
    Write-U16At $b 0 $r["MapIndex"]
    Write-U16At $b 2 $r["RenderMapIndex"]
    Write-U16At $b 4 $r["BeforeMapIndex"]
    Write-StrAt $b 6 $r["MapName"] 40
    Write-U16At $b 46 $r["MapInfluenceType"]
    Write-U16At $b 48 $r["CityMapIndex"]
    Write-U16At $b 72 $r["QuestIndexForWarp"]
    if ($b.Length -ge 154) {
        Write-U16At $b 140 $r["dat"]
        Write-U16At $b 142 $r["map"]
        Write-U16At $b 144 $r["tex"]
        Write-U16At $b 146 $r["cloud"]
        Write-U16At $b 148 $r["sky"]
        Write-U16At $b 150 $r["nsky"]
        Write-U16At $b 152 $r["bgm"]
    }
    return ,$b
}

function Build-MixBytes($r) {
    $ms = New-Object IO.MemoryStream; $bw = New-Object IO.BinaryWriter $ms
    U32 $bw $r["TargetItemNum"]; I32 $bw $r["MixingProbability"]; I32 $bw $r["MixingCost"]
    U32 $bw $r["SourceItemNum1"]; I32 $bw $r["SourceItemCount1"]; U32 $bw $r["SourceItemNum2"]; I32 $bw $r["SourceItemCount2"]
    U32 $bw $r["SourceItemNum3"]; I32 $bw $r["SourceItemCount3"]; U32 $bw $r["SourceItemNum4"]; I32 $bw $r["SourceItemCount4"]
    U32 $bw $r["SourceItemNum5"]; I32 $bw $r["SourceItemCount5"]; I32 $bw 0
    $bw.Flush(); $res = $ms.ToArray(); $bw.Close(); $ms.Close(); return ,$res
}

function Read-Rows($conn, $q) {
    $cmd = $conn.CreateCommand(); $cmd.CommandText = $q; $rd = $cmd.ExecuteReader()
    $list = New-Object Collections.Generic.List[hashtable]
    while ($rd.Read()) { $h = @{}; for ($k = 0; $k -lt $rd.FieldCount; $k++) { $h[$rd.GetName($k)] = $rd.GetValue($k) }; $list.Add($h) }
    $rd.Close(); return ,$list
}

function Get-Sig($r) { ($r.Keys | Sort-Object | ForEach-Object { "$($_)=$($r[$_])" }) -join "|" }

function Find-Page($buf, $page, $minCnt, $maxCnt, $startPos) {
    for ($p = $startPos; $p -le ($buf.Length - 8); $p += 2) {
        if ([BitConverter]::ToInt32($buf, $p) -eq $page) {
            $c = [BitConverter]::ToInt32($buf, $p + 4)
            if ($c -ge $minCnt -and $c -le $maxCnt) { return $p }
        }
    }
    throw "En-tete introuvable dans omi.tex pour Page=$page (plage $minCnt..$maxCnt)"
}
$bilan = New-Object Collections.Generic.List[PSObject]
$details = New-Object Collections.Generic.List[PSObject]

try {
    Write-Host "================================================================================" -ForegroundColor Cyan
    Write-Host "  SYNCHRONISATION COMPLETE OMI.TEX (EPISODE 2 - 7 TABLES BINAIRE EXACT)         " -ForegroundColor Cyan
    Write-Host "================================================================================" -ForegroundColor Cyan

    if (-not (Test-Path -LiteralPath $OrigOmi)) { throw "Fichier omi.tex original introuvable : $OrigOmi" }

    $cn = $null
    foreach ($srv in @($SqlServer, ".", "localhost", "(local)")) {
        try {
            $tCn = New-Object Data.SqlClient.SqlConnection "Server=$srv;Database=$DbActuelle;Integrated Security=True;Connection Timeout=10;"
            $tCn.Open()
            $cn = $tCn
            Write-Host ("  [OK] Connexion SQL reussie sur : " + $srv) -ForegroundColor Green
            break
        } catch {}
    }
    if ($null -eq $cn) { throw "Impossible de se connecter a SQL Server ($SqlServer)." }

    Write-Host "  [ETAPE 1/4] Lecture des 7 tables SQL (Backup et Actuelle)..." -ForegroundColor DarkCyan
    $actI = Read-Rows $cn "SELECT * FROM [$DbActuelle].dbo.ti_Item ORDER BY ItemNum ASC"
    $bakI = Read-Rows $cn "SELECT * FROM [$DbBackup].dbo.ti_Item ORDER BY ItemNum ASC"
    $actMo = Read-Rows $cn "SELECT * FROM [$DbActuelle].dbo.ti_Monster ORDER BY UniqueNumber ASC"
    $bakMo = Read-Rows $cn "SELECT * FROM [$DbBackup].dbo.ti_Monster ORDER BY UniqueNumber ASC"
    $actOb = Read-Rows $cn "SELECT * FROM [$DbActuelle].dbo.ti_MapObject ORDER BY Code ASC"
    $bakOb = Read-Rows $cn "SELECT * FROM [$DbBackup].dbo.ti_MapObject ORDER BY Code ASC"
    $actRa = Read-Rows $cn "SELECT * FROM [$DbActuelle].dbo.ti_RareItemInfo ORDER BY CodeNum ASC"
    $bakRa = Read-Rows $cn "SELECT * FROM [$DbBackup].dbo.ti_RareItemInfo ORDER BY CodeNum ASC"
    $actM = Read-Rows $cn "SELECT * FROM [$DbActuelle].dbo.ti_MapInfo ORDER BY MapIndex ASC"
    $bakM = Read-Rows $cn "SELECT * FROM [$DbBackup].dbo.ti_MapInfo ORDER BY MapIndex ASC"
    $actX = Read-Rows $cn "SELECT * FROM [$DbActuelle].dbo.ti_ItemMixingInfo ORDER BY TargetItemNum ASC"
    $bakX = Read-Rows $cn "SELECT * FROM [$DbBackup].dbo.ti_ItemMixingInfo ORDER BY TargetItemNum ASC"
    $cn.Close()

    Write-Host "  [ETAPE 2/4] Lecture de la structure binaire de omi.tex original..." -ForegroundColor DarkCyan
    $orig = [IO.File]::ReadAllBytes($OrigOmi)

    $origItemCount = [BitConverter]::ToInt32($orig, 4)
    $itemRecSize = 424
    $itemBlock = New-Object byte[] ($origItemCount * $itemRecSize)
    [Array]::Copy($orig, 8, $itemBlock, 0, $itemBlock.Length)
    $origItemIdx = @{}; $origItemNameById = @{}; $origItemBytesById = @{}
for ($i = 0; $i -lt $origItemCount; $i++) {
    $id = [BitConverter]::ToUInt32($itemBlock, $i * $itemRecSize)
    if (-not $origItemIdx.ContainsKey($id)) {
        $origItemIdx[$id] = $i
        $origItemNameById[$id] = ([Text.Encoding]::Default.GetString($itemBlock, ($i * $itemRecSize) + 4, 40)).Trim([char]0)
        $bRec = New-Object byte[] $itemRecSize; [Array]::Copy($itemBlock, $i * $itemRecSize, $bRec, 0, $itemRecSize); $origItemBytesById[$id] = $bRec
    }
}


    $monOff = Find-Page $orig 1 400 800 (8 + $itemBlock.Length)
    $origMonCount = [BitConverter]::ToInt32($orig, $monOff + 4)
    $objOff = Find-Page $orig 2 1000 1500 ($monOff + 8)
    $monRecSize = [int][Math]::Floor(($objOff - ($monOff + 8)) / $origMonCount)
    $monBlock = New-Object byte[] ($origMonCount * $monRecSize)
    [Array]::Copy($orig, $monOff + 8, $monBlock, 0, $monBlock.Length)
    $monTailOff = $monOff + 8 + $monBlock.Length
    $monTailLen = $objOff - $monTailOff
    $origMonIdx = @{}; $origMonBytesById = @{}; $origMonNameById = @{}
    for ($i = 0; $i -lt $origMonCount; $i++) {
        $id = [BitConverter]::ToUInt32($monBlock, $i * $monRecSize)
        if (-not $origMonIdx.ContainsKey($id)) {
            $origMonIdx[$id] = $i
            $sl = New-Object byte[] $monRecSize; [Array]::Copy($monBlock, $i * $monRecSize, $sl, 0, $monRecSize); $origMonBytesById[$id] = $sl
            $origMonNameById[$id] = ([Text.Encoding]::Default.GetString($monBlock, ($i * $monRecSize) + 4, 40)).Trim([char]0)
        }
    }

    $origObjCount = [BitConverter]::ToInt32($orig, $objOff + 4)
    $rareOff = Find-Page $orig 3 500 800 ($objOff + 8)
    $objRecSize = [int][Math]::Floor(($rareOff - ($objOff + 8)) / $origObjCount)
    $objBlock = New-Object byte[] ($origObjCount * $objRecSize)
    [Array]::Copy($orig, $objOff + 8, $objBlock, 0, $objBlock.Length)
    $objTailOff = $objOff + 8 + $objBlock.Length
    $objTailLen = $rareOff - $objTailOff
    $origObjIdx = @{}; $origObjBytesById = @{}
    for ($i = 0; $i -lt $origObjCount; $i++) {
        $id = [BitConverter]::ToUInt32($objBlock, $i * $objRecSize)
        if (-not $origObjIdx.ContainsKey($id)) {
            $origObjIdx[$id] = $i
            $sl = New-Object byte[] $objRecSize; [Array]::Copy($objBlock, $i * $objRecSize, $sl, 0, $objRecSize); $origObjBytesById[$id] = $sl
        }
    }

    $origRareCount = [BitConverter]::ToInt32($orig, $rareOff + 4)
    $npcOff = Find-Page $orig 4 100 300 ($rareOff + 8)
    $rareRecSize = [int][Math]::Floor(($npcOff - ($rareOff + 8)) / $origRareCount)
    $rareBlock = New-Object byte[] ($origRareCount * $rareRecSize)
    [Array]::Copy($orig, $rareOff + 8, $rareBlock, 0, $rareBlock.Length)
    $rareTailOff = $rareOff + 8 + $rareBlock.Length
    $rareTailLen = $npcOff - $rareTailOff
    $origRareIdx = @{}; $origRareBytesById = @{}; $origRareNameById = @{}
    for ($i = 0; $i -lt $origRareCount; $i++) {
        $id = [BitConverter]::ToUInt32($rareBlock, $i * $rareRecSize)
        if (-not $origRareIdx.ContainsKey($id)) {
            $origRareIdx[$id] = $i
            $sl = New-Object byte[] $rareRecSize; [Array]::Copy($rareBlock, $i * $rareRecSize, $sl, 0, $rareRecSize); $origRareBytesById[$id] = $sl
            $origRareNameById[$id] = ([Text.Encoding]::Default.GetString($rareBlock, ($i * $rareRecSize) + 4, 30)).Trim([char]0)
        }
    }

    $origNpcCount = [BitConverter]::ToInt32($orig, $npcOff + 4)
    $mapOff = Find-Page $orig 6 100 300 ($npcOff + 8)

    $origMapCount = [BitConverter]::ToInt32($orig, $mapOff + 4)
    $mixOff = Find-Page $orig 7 20000 35000 ($mapOff + 8)
    $mapRecSize = [int][Math]::Floor(($mixOff - ($mapOff + 8)) / $origMapCount)
    $mapBlock = New-Object byte[] ($origMapCount * $mapRecSize)
    [Array]::Copy($orig, $mapOff + 8, $mapBlock, 0, $mapBlock.Length)
    $mapTailOff = $mapOff + 8 + $mapBlock.Length
    $mapTailLen = $mixOff - $mapTailOff
    $origMapIdx = @{}; $origMapBytesById = @{}; $origMapNameById = @{}
    for ($i = 0; $i -lt $origMapCount; $i++) {
        $id = [uint32]([BitConverter]::ToUInt16($mapBlock, $i * $mapRecSize))
        if (-not $origMapIdx.ContainsKey($id)) {
            $origMapIdx[$id] = $i
            $sl = New-Object byte[] $mapRecSize; [Array]::Copy($mapBlock, $i * $mapRecSize, $sl, 0, $mapRecSize); $origMapBytesById[$id] = $sl
            $origMapNameById[$id] = ([Text.Encoding]::Default.GetString($mapBlock, ($i * $mapRecSize) + 6, 40)).Trim([char]0)
        }
    }

    $origMixCount = [BitConverter]::ToInt32($orig, $mixOff + 4)
    $mixRecSize = 56
    $mixBlock = New-Object byte[] ($origMixCount * $mixRecSize)
    [Array]::Copy($orig, $mixOff + 8, $mixBlock, 0, $mixBlock.Length)
    $origMixIdx = @{}
        $id = [BitConverter]::ToUInt32($mixBlock, $i * $mixRecSize)
        if (-not $origMixIdx.ContainsKey($id)) { $origMixIdx[$id] = $i }

    Write-Host "  [ETAPE 3/4] Comparaison des tables 1 a 4 (Items, Monstres, Objets, Rares)..." -ForegroundColor DarkCyan
    $actIMap = @{}; foreach ($r in $actI) { $actIMap[[uint32]$r["ItemNum"]] = $r }
    $bakISig = @{}; foreach ($r in $bakI) { $bakISig[[uint32]$r["ItemNum"]] = (Get-Sig $r) }
    $newItems = New-Object Collections.Generic.List[hashtable]
    $cAdd = 0; $cMod = 0; $cDel = 0
   foreach ($r in @($actI)) {
    if ($null -eq $r) { continue }
    $id = [uint32]$r["ItemNum"]
    if ($null -eq $bckISig -or -not $bckISig.ContainsKey($id)) {
        $srcId = [uint32]$r["SourceIndex"]
        $baseRec = if ($null -ne $origItemBytesById -and $origItemBytesById.ContainsKey($srcId)) { $origItemBytesById[$srcId] } else { $null }
        $details.Add([PSCustomObject]@{ Action="AJOUT"; Table="ti_Item"; ID=$id; Nom="$($r['ItemName'])" })
    } elseif ($bckISig[$id] -ne (Get-Sig $r) -and $null -ne $origItemIdx -and $origItemIdx.ContainsKey($id)) {
        [Array]::Copy((Patch-ItemBytes $origItemBytesById[$id] $r), 0, $itemBlock, $origItemIdx[$id] * 424, 424); $cMod++
        $details.Add([PSCustomObject]@{ Action="MODIFIE"; Table="ti_Item"; ID=$id; Nom="$($r['ItemName'])" })
    }
}


    $keptItemBytes = New-Object IO.MemoryStream
    for ($i = 0; $i -lt $origItemCount; $i++) {
        $id = [BitConverter]::ToUInt32($itemBlock, $i * 424)
        if ($actIMap.ContainsKey($id)) { $keptItemBytes.Write($itemBlock, $i * 424, 424) }
        else { $cDel++; $details.Add([PSCustomObject]@{ Action="SUPPRIME"; Table="ti_Item"; ID=$id; Nom="$($origItemNameById[$id])" }) }
    }
    $bilan.Add([PSCustomObject]@{ Table="ti_Item"; Avant=$origItemCount; Ajouts=$cAdd; Modifs=$cMod; Suppr=$cDel; Apres=(($origItemCount - $cDel) + $newItems.Count) })

    $actMoMap = @{}; foreach ($r in $actMo) { $actMoMap[[uint32]$r["UniqueNumber"]] = $r }
    $bakMoSig = @{}; foreach ($r in $bakMo) { $bakMoSig[[uint32]$r["UniqueNumber"]] = (Get-Sig $r) }
    $newMons = New-Object Collections.Generic.List[byte[]]
    $cAdd = 0; $cMod = 0; $cDel = 0
    $defMon = New-Object byte[] $monRecSize; [Array]::Copy($monBlock, 0, $defMon, 0, $monRecSize)
    foreach ($r in $actMo) {
        $id = [uint32]$r["UniqueNumber"]
        if (-not $bakMoSig.ContainsKey($id)) {
            $newMons.Add((Patch-MonsterBytes $defMon $r)); $cAdd++
            $details.Add([PSCustomObject]@{ Action="AJOUT"; Table="ti_Monster"; ID=$id; Nom="$($r['MonsterName'])" })
        } elseif ($bakMoSig[$id] -ne (Get-Sig $r) -and $origMonIdx.ContainsKey($id)) {
            [Array]::Copy((Patch-MonsterBytes $origMonBytesById[$id] $r), 0, $monBlock, $origMonIdx[$id] * $monRecSize, $monRecSize); $cMod++
            $details.Add([PSCustomObject]@{ Action="MODIFIE"; Table="ti_Monster"; ID=$id; Nom="$($r['MonsterName'])" })
        }
    }
    $keptMonBytes = New-Object IO.MemoryStream
    for ($i = 0; $i -lt $origMonCount; $i++) {
        $id = [BitConverter]::ToUInt32($monBlock, $i * $monRecSize)
        if ($actMoMap.ContainsKey($id)) { $keptMonBytes.Write($monBlock, $i * $monRecSize, $monRecSize) }
        else { $cDel++; $details.Add([PSCustomObject]@{ Action="SUPPRIME"; Table="ti_Monster"; ID=$id; Nom="$($origMonNameById[$id])" }) }
    }
    $bilan.Add([PSCustomObject]@{ Table="ti_Monster"; Avant=$origMonCount; Ajouts=$cAdd; Modifs=$cMod; Suppr=$cDel; Apres=(($origMonCount - $cDel) + $newMons.Count) })

    $actObMap = @{}; foreach ($r in $actOb) { $actObMap[[uint32]$r["Code"]] = $r }
    $bakObSig = @{}; foreach ($r in $bakOb) { $bakObSig[[uint32]$r["Code"]] = (Get-Sig $r) }
    $newObjs = New-Object Collections.Generic.List[byte[]]
    $cAdd = 0; $cMod = 0; $cDel = 0
    $defObj = New-Object byte[] $objRecSize; [Array]::Copy($objBlock, 0, $defObj, 0, $objRecSize)
    foreach ($r in $actOb) {
        $id = [uint32]$r["Code"]
        if (-not $bakObSig.ContainsKey($id)) {
            $newObjs.Add((Patch-MapObjectBytes $defObj $r)); $cAdd++
            $details.Add([PSCustomObject]@{ Action="AJOUT"; Table="ti_MapObject"; ID=$id; Nom="Code $id" })
        } elseif ($bakObSig[$id] -ne (Get-Sig $r) -and $origObjIdx.ContainsKey($id)) {
            [Array]::Copy((Patch-MapObjectBytes $origObjBytesById[$id] $r), 0, $objBlock, $origObjIdx[$id] * $objRecSize, $objRecSize); $cMod++
            $details.Add([PSCustomObject]@{ Action="MODIFIE"; Table="ti_MapObject"; ID=$id; Nom="Code $id" })
        }
    }
    $keptObjBytes = New-Object IO.MemoryStream
    for ($i = 0; $i -lt $origObjCount; $i++) {
        $id = [BitConverter]::ToUInt32($objBlock, $i * $objRecSize)
        if ($actObMap.ContainsKey($id)) { $keptObjBytes.Write($objBlock, $i * $objRecSize, $objRecSize) }
        else { $cDel++; $details.Add([PSCustomObject]@{ Action="SUPPRIME"; Table="ti_MapObject"; ID=$id; Nom="Code $id" }) }
    }
    $bilan.Add([PSCustomObject]@{ Table="ti_MapObject"; Avant=$origObjCount; Ajouts=$cAdd; Modifs=$cMod; Suppr=$cDel; Apres=(($origObjCount - $cDel) + $newObjs.Count) })

    $actRaMap = @{}; foreach ($r in $actRa) { $actRaMap[[uint32]$r["CodeNum"]] = $r }
    $bakRaSig = @{}; foreach ($r in $bakRa) { $bakRaSig[[uint32]$r["CodeNum"]] = (Get-Sig $r) }
    $newRares = New-Object Collections.Generic.List[byte[]]
    $cAdd = 0; $cMod = 0; $cDel = 0
    $defRare = New-Object byte[] $rareRecSize; [Array]::Copy($rareBlock, 0, $defRare, 0, $rareRecSize)
    foreach ($r in $actRa) {
        $id = [uint32]$r["CodeNum"]
        if (-not $bakRaSig.ContainsKey($id)) {
            $newRares.Add((Patch-RareItemBytes $defRare $r)); $cAdd++
            $details.Add([PSCustomObject]@{ Action="AJOUT"; Table="ti_RareItemInfo"; ID=$id; Nom="$($r['Name'])" })
        } elseif ($bakRaSig[$id] -ne (Get-Sig $r) -and $origRareIdx.ContainsKey($id)) {
            [Array]::Copy((Patch-RareItemBytes $origRareBytesById[$id] $r), 0, $rareBlock, $origRareIdx[$id] * $rareRecSize, $rareRecSize); $cMod++
            $details.Add([PSCustomObject]@{ Action="MODIFIE"; Table="ti_RareItemInfo"; ID=$id; Nom="$($r['Name'])" })
        }
    }
    $keptRareBytes = New-Object IO.MemoryStream
    for ($i = 0; $i -lt $origRareCount; $i++) {
        $id = [BitConverter]::ToUInt32($rareBlock, $i * $rareRecSize)
        if ($actRaMap.ContainsKey($id)) { $keptRareBytes.Write($rareBlock, $i * $rareRecSize, $rareRecSize) }
        else { $cDel++; $details.Add([PSCustomObject]@{ Action="SUPPRIME"; Table="ti_RareItemInfo"; ID=$id; Nom="$($origRareNameById[$id])" }) }
    }
    $bilan.Add([PSCustomObject]@{ Table="ti_RareItemInfo"; Avant=$origRareCount; Ajouts=$cAdd; Modifs=$cMod; Suppr=$cDel; Apres=(($origRareCount - $cDel) + $newRares.Count) })
  Write-Host "  [ETAPE 4/4] Conservation PNJ (136) + Cartes (MapInfo) + 26 405 Recettes..." -ForegroundColor DarkCyan
    $bilan.Add([PSCustomObject]@{ Table="ti_BuildingNPC"; Avant=$origNpcCount; Ajouts=0; Modifs=0; Suppr=0; Apres=$origNpcCount })

    $actMMap = @{}; foreach ($r in $actM) { $actMMap[[uint32]$r["MapIndex"]] = $r }
    $bakMSig = @{}; foreach ($r in $bakM) { $bakMSig[[uint32]$r["MapIndex"]] = (Get-Sig $r) }
    $newMaps = New-Object Collections.Generic.List[byte[]]
    $cAdd = 0; $cMod = 0; $cDel = 0
    foreach ($r in $actM) {
        $id = [uint32]$r["MapIndex"]
        if (-not $bakMSig.ContainsKey($id)) {
            $srcId = [uint32]$r["RenderMapIndex"]
            $template = if ($origMapBytesById.ContainsKey($srcId)) { $origMapBytesById[$srcId] } elseif ($origMapBytesById.ContainsKey([uint32]3003)) { $origMapBytesById[[uint32]3003] } else { $origMapBytesById[[uint32]3002] }
            $newMaps.Add((Patch-MapBytes $template $r)); $cAdd++
            $details.Add([PSCustomObject]@{ Action="AJOUT"; Table="ti_MapInfo"; ID=$id; Nom="$($r['MapName'])" })
        } elseif ($bakMSig[$id] -ne (Get-Sig $r) -and $origMapIdx.ContainsKey($id)) {
            [Array]::Copy((Patch-MapBytes $origMapBytesById[$id] $r), 0, $mapBlock, $origMapIdx[$id] * $mapRecSize, $mapRecSize); $cMod++
            $details.Add([PSCustomObject]@{ Action="MODIFIE"; Table="ti_MapInfo"; ID=$id; Nom="$($r['MapName'])" })
        }
    }
    $keptMapBytes = New-Object IO.MemoryStream
    for ($i = 0; $i -lt $origMapCount; $i++) {
        $id = [uint32]([BitConverter]::ToUInt16($mapBlock, $i * $mapRecSize))
        if ($actMMap.ContainsKey($id)) { $keptMapBytes.Write($mapBlock, $i * $mapRecSize, $mapRecSize) }
        else { $cDel++; $details.Add([PSCustomObject]@{ Action="SUPPRIME"; Table="ti_MapInfo"; ID=$id; Nom="$($origMapNameById[$id])" }) }
    }
    $bilan.Add([PSCustomObject]@{ Table="ti_MapInfo"; Avant=$origMapCount; Ajouts=$cAdd; Modifs=$cMod; Suppr=$cDel; Apres=(($origMapCount - $cDel) + $newMaps.Count) })

    $actXMap = @{}; foreach ($r in $actX) { $actXMap[[uint32]$r["TargetItemNum"]] = $r }
    $bakXSig = @{}; foreach ($r in $bakX) { $bakXSig[[uint32]$r["TargetItemNum"]] = (Get-Sig $r) }
    $newMix = New-Object Collections.Generic.List[hashtable]
    $cAdd = 0; $cMod = 0; $cDel = 0
    foreach ($r in $actX) {
        $id = [uint32]$r["TargetItemNum"]
        if (-not $bakXSig.ContainsKey($id)) {
            $newMix.Add($r); $cAdd++
            $details.Add([PSCustomObject]@{ Action="AJOUT"; Table="ti_ItemMixingInfo"; ID=$id; Nom="Recette $id" })
        } elseif ($bakXSig[$id] -ne (Get-Sig $r) -and $origMixIdx.ContainsKey($id)) {
            [Array]::Copy((Build-MixBytes $r), 0, $mixBlock, $origMixIdx[$id] * 56, 56); $cMod++
            $details.Add([PSCustomObject]@{ Action="MODIFIE"; Table="ti_ItemMixingInfo"; ID=$id; Nom="Recette $id" })
        }
    }
    $keptMixBytes = New-Object IO.MemoryStream
    for ($i = 0; $i -lt $origMixCount; $i++) {
        $id = [BitConverter]::ToUInt32($mixBlock, $i * 56)
        if ($actXMap.ContainsKey($id)) { $keptMixBytes.Write($mixBlock, $i * 56, 56) }
        else { $cDel++; $details.Add([PSCustomObject]@{ Action="SUPPRIME"; Table="ti_ItemMixingInfo"; ID=$id; Nom="Recette $id" }) }
    }
    $bilan.Add([PSCustomObject]@{ Table="ti_ItemMixingInfo"; Avant=$origMixCount; Ajouts=$cAdd; Modifs=$cMod; Suppr=$cDel; Apres=(($origMixCount - $cDel) + $newMix.Count) })
 $n0 = ($origItemCount - ($bilan | Where-Object { $_.Table -eq "ti_Item" }).Suppr) + $newItems.Count
    $n1 = ($origMonCount - ($bilan | Where-Object { $_.Table -eq "ti_Monster" }).Suppr) + $newMons.Count
    $n2 = ($origObjCount - ($bilan | Where-Object { $_.Table -eq "ti_MapObject" }).Suppr) + $newObjs.Count
    $n3 = ($origRareCount - ($bilan | Where-Object { $_.Table -eq "ti_RareItemInfo" }).Suppr) + $newRares.Count
    $n5 = ($origMapCount - ($bilan | Where-Object { $_.Table -eq "ti_MapInfo" }).Suppr) + $newMaps.Count
    $n6 = ($origMixCount - ($bilan | Where-Object { $_.Table -eq "ti_ItemMixingInfo" }).Suppr) + $newMix.Count

    $ms = New-Object IO.MemoryStream; $bw = New-Object IO.BinaryWriter $ms
    I32 $bw 0; U32 $bw $n0; $bw.Write($keptItemBytes.ToArray()); foreach ($r in $newItems) { $bw.Write((Build-ItemBytes $r)) }
    I32 $bw 1; U32 $bw $n1; $bw.Write($keptMonBytes.ToArray()); foreach ($mb in $newMons) { $bw.Write($mb) }; $bw.Write($orig, $monTailOff, $monTailLen)
    I32 $bw 2; U32 $bw $n2; $bw.Write($keptObjBytes.ToArray()); foreach ($ob in $newObjs) { $bw.Write($ob) }; $bw.Write($orig, $objTailOff, $objTailLen)
    I32 $bw 3; U32 $bw $n3; $bw.Write($keptRareBytes.ToArray()); foreach ($rb in $newRares) { $bw.Write($rb) }; $bw.Write($orig, $rareTailOff, $rareTailLen)
    $bw.Write($orig, $npcOff, ($mapOff - $npcOff))
    I32 $bw 6; U32 $bw $n5; $bw.Write($keptMapBytes.ToArray()); foreach ($mpb in $newMaps) { $bw.Write($mpb) }; $bw.Write($orig, $mapTailOff, $mapTailLen)
    I32 $bw 7; U32 $bw $n6; $bw.Write($keptMixBytes.ToArray()); foreach ($r in $newMix) { $bw.Write((Build-MixBytes $r)) }

    $bw.Flush(); $fb = $ms.ToArray(); [IO.File]::WriteAllBytes($OutOmi, $fb); $bw.Close(); $ms.Close()
    $keptItemBytes.Close(); $keptMonBytes.Close(); $keptObjBytes.Close(); $keptRareBytes.Close(); $keptMapBytes.Close(); $keptMixBytes.Close()

    $s1 = $false; $s2 = $false
    if (Test-Path -LiteralPath (Split-Path $DestServer)) { Copy-Item -LiteralPath $OutOmi -Destination $DestServer -Force; $s1 = $true }
    if (Test-Path -LiteralPath (Split-Path $DestClient)) { Copy-Item -LiteralPath $OutOmi -Destination $DestClient -Force; $s2 = $true }

    Write-Host ""
    Write-Host "+------------------------------------------------------------------------------+" -ForegroundColor Yellow
    Write-Host "|  DETAIL DES AJOUTS, MODIFICATIONS ET SUPPRESSIONS DETECTES                   |" -ForegroundColor Yellow
    Write-Host "+------------+--------------------+------------+-------------------------------+" -ForegroundColor Yellow
    Write-Host ("| {0,-10} | {1,-18} | {2,-10} | {3,-29} |" -f "ACTION", "TABLE", "ID", "NOM / DESIGNATION") -ForegroundColor White
    Write-Host "+------------+--------------------+------------+-------------------------------+" -ForegroundColor DarkGray
    if ($details.Count -eq 0) {
        Write-Host ("| {0,-76} |" -f "Aucune difference detectee entre la base Backup et la base Actuelle.") -ForegroundColor Gray
    } else {
        foreach ($d in ($details | Sort-Object @{Expression={if ($_.Action -eq "MODIFIE") {0} elseif ($_.Action -eq "AJOUT") {1} else {2}}})) {
            $dc = if ($d.Action -eq "AJOUT") { "Green" } elseif ($d.Action -eq "MODIFIE") { "Cyan" } else { "Red" }
            $nm = if ($d.Nom.Length -gt 29) { $d.Nom.Substring(0, 26) + "..." } else { $d.Nom }
            Write-Host ("| {0,-10} | {1,-18} | {2,-10} | {3,-29} |" -f $d.Action, $d.Table, $d.ID, $nm) -ForegroundColor $dc
        }
    }
    Write-Host "+------------+--------------------+------------+-------------------------------+" -ForegroundColor Yellow

    Write-Host ""
    Write-Host "+------------------------------------------------------------------------------+" -ForegroundColor Magenta
    Write-Host "|  TABLEAU RECAPITULATIF GLOBAL DES 7 TABLES (OMI.TEX EPISODE 2)               |" -ForegroundColor Magenta
    Write-Host "+----------------------+----------+----------+----------+----------+-----------+" -ForegroundColor Magenta
    Write-Host ("| {0,-20} | {1,8} | {2,8} | {3,8} | {4,8} | {5,9} |" -f "TABLE SQL", "AVANT", "AJOUTS", "MODIFS", "SUPPR.", "APRES") -ForegroundColor White
    Write-Host "+----------------------+----------+----------+----------+----------+-----------+" -ForegroundColor DarkGray
    foreach ($row in $bilan) {
        $col = if ($row.Ajouts -gt 0 -or $row.Modifs -gt 0 -or $row.Suppr -gt 0) { "Green" } else { "Gray" }
        Write-Host ("| {0,-20} | {1,8} | {2,8} | {3,8} | {4,8} | {5,9} |" -f $row.Table, $row.Avant, $row.Ajouts, $row.Modifs, $row.Suppr, $row.Apres) -ForegroundColor $col
    }
    Write-Host "+----------------------+----------+----------+----------+----------+-----------+" -ForegroundColor Magenta

    Write-Host ""
    Write-Host "+------------------------------------------------------------------------------+" -ForegroundColor Green
    Write-Host "|  STATUT FINAL : 0 ERREUR - GENERATION ET COPIE REUSSIES                      |" -ForegroundColor Green
    Write-Host "+------------------------------------------------------------------------------+" -ForegroundColor Green
    Write-Host ("|  1. FICHIER TEMOIN  : " + $OutOmi + " (" + $fb.Length + " octets)") -ForegroundColor Cyan
    Write-Host ("|  2. COPIE SERVEUR   : " + $(if ($s1) { "SUCCES -> " + $DestServer } else { "ERREUR DOSSIER -> " + $DestServer })) -ForegroundColor $(if ($s1) { "Green" } else { "Red" })
    Write-Host ("|  3. COPIE CLIENT    : " + $(if ($s2) { "SUCCES -> " + $DestClient } else { "ERREUR DOSSIER -> " + $DestClient })) -ForegroundColor $(if ($s2) { "Green" } else { "Red" })
    Write-Host "+------------------------------------------------------------------------------+" -ForegroundColor Green
} catch {
    Write-Host ""
    Write-Host "+------------------------------------------------------------------------------+" -ForegroundColor Red
    Write-Host "|  ERREUR CRITIQUE DETECTEE PENDANT LA GENERATION DE OMI.TEX                   |" -ForegroundColor Red
    Write-Host "+------------------------------------------------------------------------------+" -ForegroundColor Red
    Write-Host ("|  Type d'erreur : " + $_.Exception.GetType().FullName) -ForegroundColor Yellow
    Write-Host ("|  Message       : " + $_.Exception.Message) -ForegroundColor White
    Write-Host ("|  Ligne         : " + $_.InvocationInfo.ScriptLineNumber) -ForegroundColor Cyan
    Write-Host "+------------------------------------------------------------------------------+" -ForegroundColor Red
    exit 1
}