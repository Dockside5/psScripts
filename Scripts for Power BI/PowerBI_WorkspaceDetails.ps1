Import-Module MicrosoftPowerBIMgmt
Import-Module ImportExcel
Import-Module Microsoft.Graph.Authentication

Connect-PowerBIServiceAccount
Connect-MgGraph -NoWelcome

$dateTime = Get-Date -Format "yyyy_MM_dd"
$outPutFile = "c:\temp\PSOutPut\WorkSpaceDetailsNoDataSource_$dateTime.xlsx"

$scope = "Organization" #Individual
$filter = "(type eq 'Workspace') and (state eq 'Active')"

$WorkSpaceInfoAll = Get-PowerBIWorkspace -All -scope $scope -Filter $filter -Include All

$workSpaceInfo = @()
$userInfo = @()
$reportInfo = @()
$dashboardInfo = @()
$datasetsInfo = @()
$dataflowsInfo = @()
$workbooksInfo = @()

foreach ($workspace in $WorkSpaceInfoAll){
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
$workSpaceInfo | Export-Excel -Path $outPutFile -WorksheetName "WorkSpaces"
$userInfo | Export-Excel -Path $outPutFile -WorksheetName "Users"
$reportInfo  | Export-Excel -Path $outPutFile -WorksheetName "Reports"
$dashboardInfo | Export-Excel -Path $outPutFile -WorksheetName "Dashboards"
$datasetsInfo  | Export-Excel -Path $outPutFile -WorksheetName "DataSets"
$dataflowsInfo | Export-Excel -Path $outPutFile -WorksheetName "DataFlows"
$workbooksInfo | Export-Excel -Path $outPutFile -WorksheetName "Workbooks"

