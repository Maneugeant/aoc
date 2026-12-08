param(
    [Parameter(Mandatory=$true)][string] $InputFile,
    [string] $Pattern = "roygbv",
    [bool] $Rearrange = $False
)

function getDistance {
    param(
        [int] $currentIndex,
        [int] $nextIndex,
        [int] $patternLength
    )
    if($currentIndex -lt $nextIndex) {
        # If it's to the right, plain distance
        return $nextIndex - $currentIndex
    }
    # If it's to the left, then distance to the end + distance from start (wrap around)
    return $patternLength - $currentIndex + $nextIndex
}

function getBestDistance {
    param(
        [int]$currentIndex,
        [int[]]$offsets,
        [int] $patternLength
    )
    $result = $offsets | % { getDistance $currentIndex $_ $patternLength } | Sort-Object -Top 1
    return $result
}

function getWorstChar {
    param(
        [int]$currentIndex,
        [string]$pattern,
        $charToCount
    )
    for($i = 0; $i -lt $pattern.Length; $i++) {
        # Advance backwards from current index and wrap around
        $pos = ($currentIndex - $i + $pattern.Length) % $pattern.Length
        $posChar = $pattern[$pos]
        if($charToCount[$posChar] -gt 0) {
            return $posChar
        }
    }
    return 0
}

# Map of character to all indices containing it
$charToIndices = @{};
for($i = 0; $i -lt $Pattern.Length; $i++) {
    $charToIndices[$Pattern[$i]] += @($i);
}

$commands = (Get-Content -Path $InputFile).ToCharArray()

if ($Rearrange) {
    $charToCount = @{}
    $commands | % { $charToCount[$_]++ }
    $currentIndex = 0
    $result = 0
    for($i = 0; $i -lt $commands.Length; $i++) {
        $worstChar = getWorstChar $currentIndex $Pattern $charToCount
        $charToCount[$worstChar]--
        $distance = getBestDistance $currentIndex $charToIndices[$worstChar] $Pattern.Length
        $result += $distance
        $currentIndex = ($currentIndex + $distance) % $Pattern.Length
    }
    $result
    return
}

$result = 0
$currentIndex = 0
$commands | % {

    $distance = getBestDistance $currentIndex $charToIndices[$_] $Pattern.Length
    $result += $distance
    $currentIndex = ($currentIndex + $distance) % $Pattern.Length
}

$result