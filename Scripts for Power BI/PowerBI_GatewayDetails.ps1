
#Just this one alone, it has something to do with the Identity DLL that is loaded.
#https://learn.microsoft.com/en-us/powershell/module/datagateway/?view=datagateway-ps
#use the remove-module command to unload DataGateway as needed
#use Get-Module to list all loaded modules

Import-Module DataGateway
Import-Module Microsoft.Graph.Authentication

Connect-DataGatewayServiceAccount -ErrorAction Ignore
Connect-MgGraph -NoWelcome

#$PBIGateway = Get-DataGatewayDatasource | Where-Object ClusterName -eq 'PROD_PBIGateway'
#Examples of how to get the specific gateway server details.
#$PBIGateway = Get-DataGatewayDatasource | Where-Object ClusterName -eq 'PROD_PBIGateway2'
$PBIGateway = Get-DataGatewayDatasource

#Variables for the FileName
$gatewayInfo = @()
$dateTime = Get-Date -Format "yyyy_MM_dd"
$outPutNotLiveFile = "c:\temp\PSOutPut\AllGateways_NotLive_$dateTime.csv"
$outPutLiveFile = "c:\temp\PSOutPut\AllGateways_Live_$dateTime.csv"

#Pipe a Where-object to pick a more specific set of objects
#$PBIGateway | Where-object DatasourceName -like 'SAP BW - QB4*' | ForEach-Object {

$PBIGateway | ForEach-Object {
    $datagatewayUsers = @()
    $UserList = ""

    $datagatewayUsers = Get-DataGatewayClusterDatasourceUser -GatewayClusterId $_.ClusterId -GatewayClusterDatasourceId $_.Id
    foreach($gwUser in $datagatewayUsers)
        {
            #$UserList += $gwUser.UserEmailAddress + ' ; '

            $userType = if ($gwUser.PrincipalType -eq "Group") {
                $Group = Get-MgGroup -GroupId $gwUser.Identifier
                $Group.DisplayName
            } else {
                $gwUser.Identifier
            }
            $UserList += $userType + ' ; '
        }
        #$UserList = $UserListNew.TrimEnd(' ; ')

    #The -ErrorAction Ignore stops the error message from writting to the screen.
    #Expected state is that some of the Status checks fail, need the data not the screen error.
    $tempObj = [PSCustomObject]@{
        clusterName     = $_.ClusterName
        clusterId       = $_.ClusterId
        dataSourceName  = $_.DatasourceName
        dataSourceId    = $_.Id
        gatewayType     = $_.GatewayType
        dsStatus        = Get-DataGatewayClusterDatasourceStatus -GatewayClusterId $_.ClusterId -GatewayClusterDatasourceId $_.Id -ErrorAction Ignore
        gwImpactGuess   = $UserList.Length
        gwUsersList     = $UserList
    }
    $gatewayInfo += $tempObj
}

#Write the data to the csv Files.
$gatewayInfo | Where-Object dsStatus -NotContains 'Live' | Export-Csv -Path $outPutNotLiveFile -NoTypeInformation
$gatewayInfo | Where-Object dsStatus -Contains 'Live' | Export-Csv -Path $outPutLiveFile -NoTypeInformation

<# These can be run to see the results on the screen 
$gatewayInfo | Where-Object dsStatus -NotContains 'Live' | Format-Table -AutoSize
$gatewayInfo | Where-Object dsStatus -Contains 'Live' | Format-Table -AutoSize
#>

<#
Copy the Live to the new gateway server
#>


