<#
    Setup-AutoSignIn.ps1 - CuteOS
    Passwordless automatic sign-in setup. Runs once at the first sign-in after installation
    (HKLM RunOnce "PUPPYOS Auto sign-in").

    This utility never asks for, validates, or stores a user-supplied password.
    It configures AutoAdminLogon with an empty password for accounts that have no password.
    If Windows refuses the configuration, the reason is logged; no credential prompt is shown.

    Security trade-off: anyone who switches on the PC can access this account.
    Undo: powershell -File C:\ProgramData\PUPPYOS\Setup-AutoSignIn.ps1 -Disable
    Log: C:\ProgramData\PUPPYOS\autosignin.log
#>
param([switch]$Disable)
$ErrorActionPreference = 'Stop'
$Root = Join-Path $env:ProgramData 'PUPPYOS'
$LogPath = Join-Path $Root 'autosignin.log'
if (-not (Test-Path -LiteralPath $Root)) {
    New-Item -ItemType Directory -Path $Root -Force | Out-Null
}
function L([string]$m) {
    Add-Content -LiteralPath $LogPath -Value ('{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m) -ErrorAction SilentlyContinue
}

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class PuppyLsa {
    [StructLayout(LayoutKind.Sequential)] struct LSA_UNICODE_STRING {
        public ushort Length, MaximumLength;
        public IntPtr Buffer;
    }
    [StructLayout(LayoutKind.Sequential)] struct LSA_OBJECT_ATTRIBUTES {
        public int Length;
        public IntPtr RootDirectory, ObjectName;
        public uint Attributes;
        public IntPtr SecurityDescriptor, SecurityQualityOfService;
    }
    [DllImport("advapi32.dll")]
    static extern uint LsaOpenPolicy(IntPtr system, ref LSA_OBJECT_ATTRIBUTES attr, uint access, out IntPtr handle);
    [DllImport("advapi32.dll")]
    static extern uint LsaStorePrivateData(IntPtr handle, ref LSA_UNICODE_STRING key, IntPtr data);
    [DllImport("advapi32.dll")]
    static extern uint LsaClose(IntPtr handle);
    [DllImport("advapi32.dll")]
    static extern int LsaNtStatusToWinError(uint status);

    static LSA_UNICODE_STRING Make(string value) {
        LSA_UNICODE_STRING item = new LSA_UNICODE_STRING();
        item.Buffer = Marshal.StringToHGlobalUni(value);
        item.Length = (ushort)(value.Length * 2);
        item.MaximumLength = (ushort)(value.Length * 2 + 2);
        return item;
    }
    public static int Store(string name, string value) {
        LSA_OBJECT_ATTRIBUTES attr = new LSA_OBJECT_ATTRIBUTES();
        attr.Length = Marshal.SizeOf(attr);
        IntPtr policy;
        uint status = LsaOpenPolicy(IntPtr.Zero, ref attr, 0x20 | 0x2, out policy);
        if (status != 0) return LsaNtStatusToWinError(status);

        LSA_UNICODE_STRING key = Make(name);
        LSA_UNICODE_STRING secret = new LSA_UNICODE_STRING();
        IntPtr data = IntPtr.Zero;
        try {
            if (value != null) {
                secret = Make(value);
                data = Marshal.AllocHGlobal(Marshal.SizeOf(secret));
                Marshal.StructureToPtr(secret, data, false);
            }
            status = LsaStorePrivateData(policy, ref key, data);
        }
        finally {
            if (data != IntPtr.Zero) Marshal.FreeHGlobal(data);
            if (secret.Buffer != IntPtr.Zero) Marshal.FreeHGlobal(secret.Buffer);
            if (key.Buffer != IntPtr.Zero) Marshal.FreeHGlobal(key.Buffer);
            LsaClose(policy);
        }
        return status == 0 ? 0 : LsaNtStatusToWinError(status);
    }
}
'@

$winlogon = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'

function Disable-AutoSignIn {
    Set-ItemProperty -Path $winlogon -Name AutoAdminLogon -Value '0' -ErrorAction SilentlyContinue
    [void][PuppyLsa]::Store('DefaultPassword', $null)
    Remove-ItemProperty -Path $winlogon -Name DefaultPassword -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $winlogon -Name AutoLogonCount -ErrorAction SilentlyContinue
    L 'automatic sign-in disabled; stored LSA password secret cleared'
}

function Enable-PasswordlessAutoSignIn {
    if ([string]::IsNullOrWhiteSpace($env:USERNAME) -or $env:USERNAME -like '*$') {
        L 'skipped because the current identity is not an interactive user account'
        return $false
    }

    # Store an explicitly empty LSA secret. Never ask for credentials or fall back to a prompt.
    $result = [PuppyLsa]::Store('DefaultPassword', '')
    if ($result -ne 0) {
        Set-ItemProperty -Path $winlogon -Name AutoAdminLogon -Value '0' -ErrorAction SilentlyContinue
        L "could not store an empty password secret (Windows error $result); no prompt was shown"
        return $false
    }

    Set-ItemProperty -Path $winlogon -Name DefaultUserName -Value $env:USERNAME
    Set-ItemProperty -Path $winlogon -Name DefaultDomainName -Value $env:USERDOMAIN
    Remove-ItemProperty -Path $winlogon -Name DefaultPassword -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $winlogon -Name AutoLogonCount -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $winlogon -Name AutoAdminLogon -Value '1'

    L "passwordless automatic sign-in configured for $env:USERDOMAIN\$env:USERNAME; no password was requested or stored"
    return $true
}

try {
    if ($Disable) {
        Disable-AutoSignIn
        exit 0
    }

    Enable-PasswordlessAutoSignIn | Out-Null
}
catch {
    Set-ItemProperty -Path $winlogon -Name AutoAdminLogon -Value '0' -ErrorAction SilentlyContinue
    L ("automatic sign-in setup failed: " + $_.Exception.Message + "; no password prompt will be shown")
    exit 1
}
