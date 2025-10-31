
$qryValueMain = "USE DBAdmin;
select 
InstanceName, HostName, Environment, [Active]
from DatabaseServerInstance
where [Active] = 'Y' and Environment like 'Prod%' "

$qryResult = Invoke-DbaQuery -SqlInstance 'SP-GRRSQLZL' -Query $qryValueMain
#$qryResult 

#Get-DbaDbTable -SqlInstance 'SPMASV-SQLV1'

$databaseTables = @()

#will need a for each loop
$qryResult | ForEach-Object {
    $instanceName = $_.InstanceName
    $dbaTable = Get-DbaDbTable -SqlInstance $instanceName
    foreach ($table in $dbaTable){
        $tempTableObj = [PSCustoMObject]@{
            'ComputerName' = $table.ComputerName ;
            'InstanceName' = $table.InstanceName ;
            'SqlInstance' = $table.SqlInstance ;
            'Database' = $table.Database ;
            'Schema' = $table.Schema ;
            'Table_Name' = $table.Name ;
        }
        $databaseTables += $tempTableObj
    }
}

$dateTime = Get-Date -Format "yyyy_MM_dd"
$outPutFile = "c:\temp\PSOutPut\TableList_$dateTime.csv"

$databaseTables | Export-Csv -Path $outPutFile -NoTypeInformation