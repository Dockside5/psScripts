Import-Module dbaTools
Import-Module SQLSERVER
Import-Module MicrosoftPowerBIMgmt
Import-Module AzureAD 
Import-Module Az


$sqlInst = 'SPMASV-IGNSQL02'

$cpuUsage = Get-DbaCpuUsage -SqlInstance $sqlInst
#$cpuUsage | Out-File -FilePath 'c:\temp\PSOutPut\cpuReport.txt'
$cpuUsage | Export-Csv -Path 'c:\temp\PSOutPut\cpuReport.csv' -NoTypeInformation

$cpuUsage.Process | Out-File -FilePath 'c:\temp\PSOutPut\cpuReportProcess.txt'
#$cpuUsage.Process | Export-Csv -Path 'c:\temp\PSOutPut\cpuReportProcess.csv' -NoTypeInformation

#find processes that are above 50 percent
$processList = Get-DbaProcess -SqlInstance $sqlInst | Where-Object Cpu -GT 50
$processList | Export-Csv -Path 'c:\temp\PSOutPut\processList.csv' -NoTypeInformation

#Get-DbaTopResourceUsage -SqlInstance $sqlInst