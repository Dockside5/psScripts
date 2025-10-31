
Import-Module MicrosoftPowerBIMgmt
Connect-PowerBIServiceAccount

# Define the workspace and user to remove
$workspaceName = "TEST IT PMO"
$userEmail = "svcavepointbackup@dart.biz"

# Get the workspace
$workspace = Get-PowerBIWorkspace -Scope Organization -Name $workspaceName
#OR
$workspace = Get-PowerBIWorkspace -Scope Organization -Id 62727e16-ff30-4659-8765-3f775145e7d6
$workspace

#This will remove the user
#Remove-PowerBIWorkspaceUser -Scope Organization -Id $workspace.Id -UserPrincipalName $userEmail