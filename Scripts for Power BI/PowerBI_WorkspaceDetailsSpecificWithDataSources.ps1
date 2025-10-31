#Power BI list Workspace, Data Set, Data Sources
#When dealing with the Data Sources API, a 300 per hour limit is set by Microsoft.
#Good Script Keep this one

<#
    To work around the call rate limit
    Generate a list of workspace ID's.
    Build a cross referance sheet to keep track of them.
    Use the $list variable to load in workspace id's.
    The Syntax needs the single quote: 'WorkspaceID'
    One Workspace ID per line.
    Keep the list to 20 Workspace ID's or less.
    Adding more than 20 Workspace ID's at a time will end up with a 429 rate limit error.
#>

#Modules to Import
Import-Module MicrosoftPowerBIMgmt
Import-Module ImportExcel
Import-Module Microsoft.Graph.Authentication

#Connections, run each line one at a time.
#This will connect the SA Account to Power BI and Graph "Formaly Microsoft Entra"
Connect-PowerBIServiceAccount
Connect-MgGraph -NoWelcome

#Get ALL of the Workspace Information
$scope = "Organization" #Individual
$filter = "(type eq 'Workspace') and (state eq 'Active')"
$WorkSpaceInfoAll = Get-PowerBIWorkspace -All -scope $scope -Filter $filter -Include All

#Define a specific file name
$dateTime = Get-Date -Format "yyyy_MM_dd-HH_mm"
$outPutFile = "c:\temp\PSOutPut\WorkSpaceDetails_$dateTime.xlsx"

#The list value of the Workspace IDs:
    $list = @(
        'ee5f062e-b6bd-4239-9221-3a8ddcc1a3f7'
        '84e01ae9-5c32-41d5-a3d0-2c891e73f0e3'
    )

<#
#This is an example if you know the name of the work space.
$list = @()
$WorkSpaceInfoAll | Where-Object Name -Like 'Service Desk*'
foreach($WorkSpaceInfo in $WorkSpaceInfoAll | Where-Object Name -Like 'Service Desk*' ){
    $list += $WorkSpaceInfo.Id
}
#>

#Used for the rest of the steps to only look at objects in the Works Space ID(s) supplied
$filtered = $WorkSpaceInfoAll | Where-Object { $list -contains $_.Id }

#Variables to hold the data
$workSpaceInfo = @()
$userInfo = @()
$reportInfo = @()
$dashboardInfo = @()
$datasetsInfo = @()
$dataflowsInfo = @()
$workbooksInfo = @()
$dataSourceInfoAll = @()

#ForEach Loop to get the data
foreach ($workspace in $filtered){

    #This helps To reduce the Microsoft Fabric limits
    Start-Sleep -Seconds 15

    #build out workspace info
    $workspaceIDValue = $workspace.Id
    $workspaceNameValue = $workspace.Name

    $tempWorkspace = [PSCustoMObject]@{
        'WorkspaceID' = $workspaceIDValue
        'WorkspaceName' = $workspaceNameValue
        'WorkspaceState' = $workspace.State
        'WorkspaceIsOrphaned' = $workspace.IsOrphaned
        'WorkspaceCapacityId' = $workspace.CapacityId
        'WorkspaceReportCount' = ($workspace.Reports.Id | Measure-Object).Count
        'WorkspaceUsersCount' =  ($workspace.Users.Identifier | Measure-Object).Count
        'WorkspaceDashboardsCount' = ($workspace.Dashboards.Id | Measure-Object).Count
        'WorkspaceDataSetCount' = ($workspace.Datasets.Id | Measure-Object).Count
        'WorkspaceDataSourcesCount' = ($workspace.Datasets.Datasources.Count)
        'WorkspaceDataFlowsCount' = ($workspace.Dataflows.Id | Measure-Object).Count
        'WorkspaceWorkBooksCount' = ($workspace.Workbooks | Measure-Object).Count
        }
        $workSpaceInfo+=$tempWorkspace

    #build out users info
    #This is why we have the Graph connection
    foreach($user in $workspace.Users){
        $userName = if ($user.PrincipalType -eq "Group") {
            $Group = Get-MgGroup -GroupId $user.Identifier
            $Group.DisplayName
            } else {
            $user.Identifier
            }

        $tempUserInfo = [PSCustomObject]@{
        'WorkspaceID' = $workspaceIDValue
        'WorkspaceName' = $workspaceNameValue
        'UserAccessRight' = $user.AccessRight
        'UserIdentifier' = $user.Identifier
        'UserName' = $userName
        'UserPrincipalType' = $user.PrincipalType
        }
        $userInfo+=$tempUserInfo
    }

    #build out Reports
    foreach($report in $workspace.Reports){
        $tempReportInfo = [PSCustomObject]@{
        'WorkspaceID' = $workspaceIDValue
        'WorkspaceName' = $workspaceNameValue
        'ReportName' = $report.Name
        'ReportID' = $report.Id
        'ReportDataSetID' = $report.DatasetId
        }
        $reportInfo+=$tempReportInfo
    }    
    
    #build out Dashboards
    foreach($dashboard in $workspace.Dashboards){
        $tempDashboardInfo = [PSCustomObject]@{
        'WorkspaceID' = $workspaceIDValue
        'WorkspaceName' = $workspaceNameValue
        'DashboardName' = $dashboard.Name
        'DashboardID' = $dashboard.Id
        }
        $dashboardInfo+=$tempDashboardInfo
    }      
    
    #build out Datasets
    #This is the section for DataSets and DataSources
    #The issue with the throttling is at this point in the script.
    foreach($dataset in $workspace.Datasets){
        $tempDatasetsInfo = [PSCustomObject]@{
        'WorkspaceID' = $workspaceIDValue
        'WorkspaceName' = $workspaceNameValue
        'WSDataSrcCnt' = $workspace.Datasets.Datasources.Count
        'DataSetName' = $dataset.Name
        'DataSetID' = $dataset.Id
        'DataSetConfiguredBy' = $dataset.ConfiguredBy
        'DataSetContentProviderType' = $dataset.ContentProviderType    
        'DataSetCreatedDate' = $dataset.CreatedDate 
        'DataSetWebUrl' = $dataset.WebUrl
        }
        
        #Start for DataSources
        #This is the complicated part
        #The only way to link a Datasource ID is to check every datasource
        #Manual work is needed to filter this out, useing Excel.
        $datasetId = $dataset.Id
        $datasourceUrl = "https://api.powerbi.com/v1.0/myorg/admin/datasets/$datasetId/datasources"
        $datasourceListValues = (Invoke-PowerBIRestMethod -Method GET -Url $datasourceUrl | ConvertFrom-Json).Value

            foreach($datasourceListValue in $datasourceListValues){
                $tempDataSourceReport = [PSCustoMObject]@{
                'WorkspaceID' = $workspaceIDValue
                'WorkspaceName' = $workspaceNameValue
                'dataSourceName'          = $datasourceListValue.name #depcicated per documentation
                'dataSourceConnString'   = $datasourceListValue.connectionString #depcicated per documentation
                'dataSourceType'      = $datasourceListValue.datasourceType ;
                'dataSourceConnDetails'    = $datasourceListValue.connectionDetails ;
                'dataSourceGatewayId' = $datasourceListValue.gatewayId
                'dataSourceId'     = $datasourceListValue.datasourceId
                'datasetId' =      $datasetId
                }
            
                $dataSourceInfoAll += $tempDataSourceReport
            }
        #End for DataSources

        $datasetsInfo+=$tempDatasetsInfo
    }

    #build out Dataflows
    foreach($dataflow in $workspace.Dataflows){
        $tempDataflowInfo = [PSCustomObject]@{
        'WorkspaceID' = $workspaceIDValue
        'WorkspaceName' = $workspaceNameValue
        'DataFlowName' = $dataflow.Name
        'DataFlowID' = $dataflow.Id
        'DataFlowConfiguredBy' = $dataflow.ConfiguredBy
        'DataFlowDescription'  = $dataflow.Description
        'DataFlowModelUrl'     = $dataflow.ModelUrl
        }
        $dataflowsInfo+=$tempDataflowInfo
    }    

    #buld out Workbooks
    foreach($workbook in $workspace.Workbooks){
        $tempworkbookInfo = [PSCustomObject]@{
        'WorkspaceID' = $workspaceIDValue
        'WorkspaceName' = $workspaceNameValue
        'WorkBookName' = $workbook.Name
        'WorkBookDataSetID' = $workbook.DatasetId
        }
        $workbooksInfo+=$tempworkbookInfo
    }    
}

#Write all of the collected data to seperate Excel Worksheets in one Excel Workbook.
$workSpaceInfo | Export-Excel -Path $outPutFile -WorksheetName "WorkSpaces"
$userInfo | Export-Excel -Path $outPutFile -WorksheetName "Users"
$reportInfo  | Export-Excel -Path $outPutFile -WorksheetName "Reports"
$dashboardInfo | Export-Excel -Path $outPutFile -WorksheetName "Dashboards"
$datasetsInfo  | Export-Excel -Path $outPutFile -WorksheetName "DataSets"
$dataflowsInfo | Export-Excel -Path $outPutFile -WorksheetName "DataFlows"
$workbooksInfo | Export-Excel -Path $outPutFile -WorksheetName "Workbooks"
$dataSourceInfoAll | Export-Excel -Path $outPutFile -WorksheetName "DataSources"

#Lists the file that was generated so it can be copied.
$outPutFile


