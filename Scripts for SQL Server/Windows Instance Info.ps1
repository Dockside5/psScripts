
# SPMASV-SQLU

# Get-CimInstance -ClassName Win32_ComputerSystem -CimSession SPMASV-SQLU
# Get-CimInstance -ClassName Win32_QuickFixEngineering -CimSession SP-TIJVSQL01



$s = New-CimSession -ComputerName 'SPMASV-SQLU'
Get-CimInstance -ClassName Win32_ComputerSystem -CimSession $s
Get-CimInstance -ClassName Win32_QuickFixEngineering -CimSession $s

Get-CimInstance -ClassName Win32_QuickFixEngineering -Property HotFixId |
    Select-Object -Property HotFixId