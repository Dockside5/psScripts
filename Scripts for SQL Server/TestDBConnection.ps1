$sqlInst = 'SPWMDV-CAPITA01'
#$sqlInst = 'SP-TIJIGNSQL02'
#$sqlInst = 'SP-TIJVSQL01'

$qryValue = "USE DBAdmin;
select 
InstanceName, HostName, Environment, [Active]
from DatabaseServerInstance
where InstanceName 
like '%" + $sqlInst + "%';"

Write-Output $sqlInst ' Information '

$qryResult = Invoke-DbaQuery -SqlInstance 'SP-GRRSQLZL' -Query $qryValue
$testConn = Test-DbaConnection -SkipPSRemoting -SqlInstance $sqlInst

ping $sqlInst
nslookup $sqlInst

$testConn | Write-Output
$qryResult | Write-Output


