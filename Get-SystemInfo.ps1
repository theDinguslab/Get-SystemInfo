<#
Dave Ramsay
Student# 1358998
This powershell script gathers system, OS, network adapter & IP address information 
and writes it to a text file in the current user's home directory.
#>


<#Get-GeneralInfo function#>
function Get-GeneralInfo {
    #Make function behave like an advanced cmdlet
    [CmdletBinding()]
    param()

    #Obtain hostname and store it in a variable
    $Hostname = $env:COMPUTERNAME

    #Create variable containing the fully qualified file name in current users home directory
    $FilePath = Join-Path -Path $HOME -ChildPath "$Hostname.txt"

    #Use appropriate CIM class to obtain OS information
    $OSInfo = Get-CimInstance -ClassName Win32_OperatingSystem

    #Write 'Hostname: ' followed by the hostname to the file and overwriting if it already exists
    "Hostname: $Hostname" | Out-File -FilePath $FilePath

    #Append operating system information to file without overwriting existing contents
    $OSInfo | Format-List | Out-File -FilePath $FilePath -Append

    #Return fully qualified file name using a return statement
    return $FilePath
}



<#Get-NetworkInfo function#>
function Get-NetworkInfo {
    #Make function behave like an advanced cmdlet
    [CmdletBinding()]
    param(
        #Accept mandatory parameter named 'Path' with no default value
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    #Check if the specified file exists and exit without producing output if not
    if (Test-Path -Path $Path -PathType Leaf) {
        
        #Use appropriate CIM class to retrieve all network adapters
        $Adapters = @(Get-CimInstance -ClassName Win32_NetworkAdapter)

        #Use appropriate cmdlet to get all IP addresses used by system
        $IPAddresses = @(Get-NetIPAddress)

        #Append number of network adapters on a single line
        "Number of network adapters: $($Adapters.Count)" | Out-File -FilePath $Path -Append

        #Append list of network adapters to the file
        $Adapters | Format-List | Out-File -FilePath $Path -Append

        #Append number of IP addresses on a single line
        "Number of IP Addresses: $($IPAddresses.Count)" | Out-File -FilePath $Path -Append

        #Append IP addresses formatted as a list with specific attributes in exact order
        $IPAddresses | Format-List -Property InterfaceAlias, IPAddress, PrefixLength, AddressFamily | Out-File -FilePath $Path -Append
    }
    else {
        return
    }
}


#Call both functions at the end and passing the return value of Get-GeneralInfo to Get-NetworkInfo
$OutputFile = Get-GeneralInfo
Get-NetworkInfo -Path $OutputFile