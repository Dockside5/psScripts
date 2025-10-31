$qryValueMain = "USE DBAdmin;
select 
InstanceName, HostName, Environment, [Active]
from DatabaseServerInstance
where [Active] = 'Y' and Environment like 'Prod%' "

$qryResult = Invoke-DbaQuery -SqlInstance 'SP-GRRSQLZL' -Query $qryValueMain
#$qryResult 

$diskSpace = @()
#will need a for each loop
$qryResult | ForEach-Object {
    $serverDrive = $_.HostName
    $serverDrive
    #$diskSpace += Get-DbaDiskSpace -computername $serverDrive
    $diskSpace += Get-DbaDiskSpace -computername $serverDrive -Unit GB
}

#$sqlName = 'SPMASV-SQLU'
#$diskSpace = Get-DbaDiskSpace -computername $sqlName

$dateTime = Get-Date -Format "yyyy_MM_dd"
$outPutFile = "c:\temp\PSOutPut\PercentFree_$dateTime.csv"
$outPutFileLessSwap = "c:\temp\PSOutPut\PercentFreeLessSwap_$dateTime.csv"

#return only the 
$resultValue = $diskSpace | Where-Object PercentFree -lt 25
$resultValue | Export-Csv -Path $outPutFile -NoTypeInformation
#$resultValue

$resultValueLessSwap = $diskSpace | Where-Object PercentFree -lt 25 | Where-Object Label -Notlike "swap*"
$resultValueLessSwap | Export-Csv -Path $outPutFileLessSwap -NoTypeInformation
$resultValueLessSwap



<#
$diskSpace | Where-Object -Property 'PercentFree'
$diskSpace.PercentFree
$diskSpace.PercentFree | Where-Object -Property 'PercentFree' -LT -Value 42
$diskSpace.PercentFree -lt 42
#>


######################
#$diskSpace | Export-Csv -Path c:\temp\PSOutPut\diskSpaceAll.csv -NoTypeInformation

#$diskSpace | Where-Object ComputerName -like "*SP-GRRSQLZ*"

#$diskSpace | Where-Object ComputerName -like '*SD-*'
#$qryResult | Where-Object Environment -like 'Dev*'
#$diskSpace | Where-Object PercentFree -lt 15
#$resultValue | Where-Object ComputerName -like "SD-MASIGNSQL02*"
#$resultValue | Where-Object Label -Notlike "swap*"


#Get-DbaDiskSpace -computername 'SD-MASIGNSQL02' -Unit GB

$diskSpace | Where-Object PercentFree -lt 25 | Where-Object Label -Notlike "swap*"