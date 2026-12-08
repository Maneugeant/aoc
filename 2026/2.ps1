param(
    [Parameter(Mandatory=$true)][string] $InputFile,
    [string] $Pattern = "roygbv"
)

function getDistance {
    param(
        [int] $currentIndex,
        [int] $nextIndex,
        [int] $patternLength
    )
    Write-Host "Get distance $currentIndex $nextIndex $patternLength"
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

$commands = Get-Content -Path $InputFile

# Map of character to all indices containing it
$charToIndices = @{};
for($i = 0; $i -lt $Pattern.Length; $i++) {
    $charToIndices[$Pattern[$i]] += @($i);
}

$result = 0
$currentIndex = 0
$commands.ToCharArray() | % {

    $distance = getBestDistance $currentIndex $charToIndices[$_] $Pattern.Length
    $result += $distance
    $prevIndex = $currentIndex
    $currentIndex = ($currentIndex + $distance) % $Pattern.Length
    Write-Host "$_ Advance $prevIndex by $distance to $currentIndex total $result"
}

$result