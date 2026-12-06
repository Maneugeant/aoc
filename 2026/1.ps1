param(
    [Parameter(Mandatory=$true)][string] $InputFile,
    [int] $BestCount = 3,
    [bool] $DoLess = $false
)

function isGreater {
    param(
        [int]$l,
        [int]$r
    )
    return $l -gt $r
}

function isLess {
    param(
        [int]$l,
        [int]$r
    )
    return $l -lt $r
}

Write-Host "Finding best $BestCount ids in $InputFile"
$cmp = @{}
if($DoLess) {
    Write-Host "Meaning least common"
    $cmp = ${function:isLess}
}
else {
    Write-Host "Meaning most common"
    $cmp = ${function:isGreater}
}

if($BestCount -le 0) {
    throw "Invalid count $BestCount"
}

$inputText = Get-Content -Path $InputFile
$idToCount = @{}

#Put them all into a map and count duplicates as the value
foreach($id in $inputText) {
    try {
        $idNum = [int]$id
        if($idToCount.Contains($idNum)) {
            $idToCount[$idNum]++
        }
        else {
            $idToCount[$idNum] = 1
        }
    }
    catch {}
}

if($idToCount.Count -lt $BestCount) {
    $found = $idToCount.Count;
    throw "Not enough elements ($found) to produce best $BestCount"
}

#Start with the first few as "best"
$bestKeys = $idToCount.GetEnumerator() | Select-Object -First $BestCount | % { $_.Name }
$bestValues = $idToCount.GetEnumerator() | Select-Object -First $BestCount | % { $_.Value }
Write-Host "Best keys start $bestKeys with values $bestValues"

#Iterate to find the actual best
$replacements = @()
foreach($keyVal in $idToCount.GetEnumerator()) {
    for($i = 0; $i -lt $bestKeys.Count; ++$i) {
        $thisKey = $bestKeys[$i]
        $thisValue = $idToCount[$thisKey]
        if(& $cmp $keyVal.Value $thisValue) {
            $bestKeys[$i] = $keyVal.Name
            $bestValues[$i] = $keyVal.Value
            # Add this to a list to see if any of the other best keys should now consider this value
            $replacements += @($thisKey)
            break
        }
    }
    # See if recently replaced key is better than one of the other "best"
    for($j = 0; $j -lt $replacements.Count; ++$j) {
        $tryKey = $replacements[$j]
        $tryValue = $idToCount[$tryKey]
        for($i = 0; $i -lt $bestKeys.Count; ++$i) {
            $thisKey = $bestKeys[$i]
            $thisValue = $idToCount[$thisKey]
            if(& $cmp $tryValue $thisValue) {
                $bestKeys[$i] = $tryKey
                $bestValues[$i] = $tryValue
                $replacements += @($thisKey)
                break
            }
        }
    }
    $replacements = @()
}

$product = 1;
foreach($best in $bestKeys) {
    $product *= $best
}

Write-Host "Best values are $bestKeys repeated $bestValues with a product of $product"
