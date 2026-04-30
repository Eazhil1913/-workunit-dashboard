# ================================
# USER INPUT
# ================================
$empID = Read-Host "Enter Employee ID (e.g., 17491)"
$dateInput = Read-Host "Enter Date (DD-MM-YYYY)"

# Convert input date to file format (YYYYMMDD)
try {
    $dateObj = [datetime]::ParseExact($dateInput, "dd-MM-yyyy", $null)
    $fileDate = $dateObj.ToString("yyyyMMdd")
} catch {
    Write-Host "❌ Invalid date format. Use DD-MM-YYYY"
    exit
}

# ================================
# CONFIG
# ================================
$path = "\\192.168.13.248\g\DMP PROJECT\1000_APD_RFDB_QA_Tool_Data\Production"
$outputFile = "$env:USERPROFILE\Desktop\${empID}_dashboard.csv"

# ================================
# CHECK PATH
# ================================
if (!(Test-Path $path)) {
    Write-Host "❌ Path not accessible"
    exit
}

# ================================
# COLLECT DATA
# ================================
$data = @()

Get-ChildItem $path -File | ForEach-Object {
    try {
        $owner = (Get-Acl $_.FullName).Owner
    } catch {
        return
    }

    if ($owner -like "*$empID*") {

        $parts = $_.BaseName -split "_"

        if ($parts.Count -ge 2) {

            if ($parts[1] -eq $fileDate) {

                $formattedDate = $dateObj.ToString("dd-MM-yyyy")

                $data += [PSCustomObject]@{
                    WorkUnitID = $parts[0]
                    Date       = $formattedDate
                }
            }
        }
    }
}

# ================================
# NO DATA CHECK
# ================================
if ($data.Count -eq 0) {
    Write-Host "⚠️ No data found for EmpID $empID on $dateInput"
    exit
}

# ================================
# BUILD OUTPUT
# ================================
$output = @()

# Date header
$output += [PSCustomObject]@{
    NAME = ""
    EMPID = ""
    WORKUNIT = ""
    DATE = "DATE $dateInput"
}

$output += [PSCustomObject]@{ NAME=""; EMPID=""; WORKUNIT=""; DATE="" }

# Name section
$output += [PSCustomObject]@{
    NAME = "NAME"
    EMPID = "EMP ID"
    WORKUNIT = ""
    DATE = ""
}

$output += [PSCustomObject]@{
    NAME = "USER"   # You can replace with actual name mapping if needed
    EMPID = $empID
    WORKUNIT = ""
    DATE = ""
}

$output += [PSCustomObject]@{ NAME=""; EMPID=""; WORKUNIT=""; DATE="" }

# Table header
$output += [PSCustomObject]@{
    NAME = ""
    EMPID = ""
    WORKUNIT = "WORK UNIT ID'S"
    DATE = "DATE"
}

# Data rows
foreach ($item in $data) {
    $output += [PSCustomObject]@{
        NAME = ""
        EMPID = ""
        WORKUNIT = $item.WorkUnitID
        DATE = $item.Date
    }
}

# ================================
# EXPORT
# ================================
$output | Export-Csv $outputFile -NoTypeInformation

Write-Host "✅ Dashboard created: $outputFile"
