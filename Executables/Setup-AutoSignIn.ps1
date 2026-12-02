<#
    Setup-AutoSignIn.ps1 - PUPPYOS
    Auto sign-in is part of PUPPYOS (no toggle). Runs once at the first sign-in after the install
    (HKLM RunOnce "PUPPYOS Auto sign-in"):
      - account without a password: enabled straight away, nothing to type
      - account with a password: one small window asks for it once; it is checked and stored as an
        encrypted LSA secret (like Windows' own auto-logon / Sysinternals Autologon), never as text
    Security trade-off: anyone who switches the PC on gets into the account.
    Undo (not exposed in PUPPYOS): powershell -File C:\ProgramData\PUPPYOS\Setup-AutoSignIn.ps1 -Disable
    Log: C:\ProgramData\PUPPYOS\autosignin.log
#>
param([switch]$Disable)
$ErrorActionPreference = 'Continue'
$Root = Join-Path $env:ProgramData 'PUPPYOS'
function L($m) { Add-Content -LiteralPath (Join-Path $Root 'autosignin.log') -Value ('{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m) -ErrorAction SilentlyContinue }
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class PuppyLsa {
    [StructLayout(LayoutKind.Sequential)] struct LSA_UNICODE_STRING { public ushort Length, MaximumLength; public IntPtr Buffer; }
    [StructLayout(LayoutKind.Sequential)] struct LSA_OBJECT_ATTRIBUTES { public int Length; public IntPtr RootDirectory, ObjectName; public uint Attributes; public IntPtr SecurityDescriptor, SecurityQualityOfService; }
    [DllImport("advapi32.dll")] static extern uint LsaOpenPolicy(IntPtr system, ref LSA_OBJECT_ATTRIBUTES attr, uint access, out IntPtr handle);
    [DllImport("advapi32.dll")] static extern uint LsaStorePrivateData(IntPtr handle, ref LSA_UNICODE_STRING key, IntPtr data);
    [DllImport("advapi32.dll")] static extern uint LsaClose(IntPtr handle);
    [DllImport("advapi32.dll")] static extern int LsaNtStatusToWinError(uint status);
    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern bool LogonUser(string user, string domain, string pass, int type, int provider, out IntPtr token);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
    static LSA_UNICODE_STRING Make(string s) {
        LSA_UNICODE_STRING u = new LSA_UNICODE_STRING();
        u.Buffer = Marshal.StringToHGlobalUni(s); u.Length = (ushort)(s.Length * 2); u.MaximumLength = (ushort)(s.Length * 2 + 2);
        return u;
    }
    public static int Store(string name, string value) {
        LSA_OBJECT_ATTRIBUTES a = new LSA_OBJECT_ATTRIBUTES(); a.Length = Marshal.SizeOf(a);
        IntPtr h; uint st = LsaOpenPolicy(IntPtr.Zero, ref a, 0x20 | 0x2, out h);
        if (st != 0) return LsaNtStatusToWinError(st);
        LSA_UNICODE_STRING k = Make(name);
        IntPtr pv = IntPtr.Zero;
        if (value != null) { LSA_UNICODE_STRING v = Make(value); pv = Marshal.AllocHGlobal(Marshal.SizeOf(v)); Marshal.StructureToPtr(v, pv, false); }
        st = LsaStorePrivateData(h, ref k, pv);
        LsaClose(h);
        return st == 0 ? 0 : LsaNtStatusToWinError(st);
    }
    // interactive logon test (works for local and Microsoft-account passwords); returns Win32 error, 0 = OK
    public static int Check(string user, string domain, string pass) {
        IntPtr t; if (LogonUser(user, domain, pass, 2, 0, out t)) { CloseHandle(t); return 0; }
        return Marshal.GetLastWin32Error();
    }
}
'@
$wl = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
function Enable([string]$pw) {
    $rc = [PuppyLsa]::Store('DefaultPassword', $pw)
    if ($rc -ne 0) { L "could not store the password (error $rc)"; return $false }
    Set-ItemProperty -Path $wl -Name DefaultUserName -Value $env:USERNAME
    Set-ItemProperty -Path $wl -Name DefaultDomainName -Value $env:USERDOMAIN
    Set-ItemProperty -Path $wl -Name AutoAdminLogon -Value '1'
    Remove-ItemProperty -Path $wl -Name DefaultPassword -ErrorAction SilentlyContinue
    New-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\PasswordLess\Device' -Name DevicePasswordLessBuildVersion -Value 0 -PropertyType DWord -Force | Out-Null
    L "auto sign-in enabled for $env:USERDOMAIN\$env:USERNAME"; return $true
}
if ($Disable) {
    Set-ItemProperty -Path $wl -Name AutoAdminLogon -Value '0'
    [void][PuppyLsa]::Store('DefaultPassword', $null)
    L 'auto sign-in disabled'; exit 0
}
if ($env:USERNAME -like '*$') { L 'install-time run - skipped (runs at the first sign-in)'; exit 0 }

# 1326 = wrong password; blank passwords may be refused for this test (1327) even when they are right
$rc = [PuppyLsa]::Check($env:USERNAME, $env:USERDOMAIN, '')
if ($rc -eq 0) { [void](Enable ''); exit 0 }

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$f = New-Object System.Windows.Forms.Form
$f.Text = 'PUPPYOS - automatic sign-in'; $f.FormBorderStyle = 'FixedDialog'; $f.StartPosition = 'CenterScreen'; $f.TopMost = $true
$f.MaximizeBox = $false; $f.MinimizeBox = $false; $f.ClientSize = New-Object System.Drawing.Size(400, 176)
$f.BackColor = [System.Drawing.Color]::FromArgb(18, 10, 31); $f.ForeColor = [System.Drawing.Color]::White; $f.Font = New-Object System.Drawing.Font('Segoe UI', 9)
$l = New-Object System.Windows.Forms.Label; $l.Location = New-Object System.Drawing.Point(16, 12); $l.Size = New-Object System.Drawing.Size(370, 58)
$l.Text = "PUPPYOS signs you in automatically. Type the password of $env:USERNAME once`r`n(Microsoft account: its password, not the PIN). It is stored encrypted.`r`nLeave it empty if the account has no password."
$f.Controls.Add($l)
$tb = New-Object System.Windows.Forms.TextBox; $tb.Location = New-Object System.Drawing.Point(16, 78); $tb.Size = New-Object System.Drawing.Size(368, 24); $tb.UseSystemPasswordChar = $true
$tb.BackColor = [System.Drawing.Color]::FromArgb(30, 17, 50); $tb.ForeColor = [System.Drawing.Color]::White; $f.Controls.Add($tb)
$msg = New-Object System.Windows.Forms.Label; $msg.Location = New-Object System.Drawing.Point(16, 108); $msg.Size = New-Object System.Drawing.Size(370, 20); $msg.ForeColor = [System.Drawing.Color]::FromArgb(255, 140, 170); $f.Controls.Add($msg)
$ok = New-Object System.Windows.Forms.Button; $ok.Text = 'Save'; $ok.Location = New-Object System.Drawing.Point(204, 134); $ok.Size = New-Object System.Drawing.Size(86, 30)
$sk = New-Object System.Windows.Forms.Button; $sk.Text = 'Not now'; $sk.Location = New-Object System.Drawing.Point(298, 134); $sk.Size = New-Object System.Drawing.Size(86, 30)
foreach ($b in $ok, $sk) { $b.FlatStyle = 'Flat'; $b.BackColor = [System.Drawing.Color]::FromArgb(46, 26, 76); $b.ForeColor = [System.Drawing.Color]::White; $f.Controls.Add($b) }
$f.AcceptButton = $ok; $f.CancelButton = $sk
$script:tries = 0
$ok.Add_Click({
    $pw = $tb.Text
    $c = [PuppyLsa]::Check($env:USERNAME, $env:USERDOMAIN, $pw)
    $script:tries++
    if ($c -eq 0 -or $script:tries -ge 2) {
        if ($c -ne 0) { L "password could not be verified (error $c) - stored anyway after a second try" }
        if (Enable $pw) { $f.Tag = 'ok'; $f.Close() } else { $msg.Text = 'Could not save it - run PUPPYTOOL > Repair.' }
    } else { $msg.Text = 'Windows did not accept that password. Check it and press Save again.' }
})
[void]$f.ShowDialog()
if ($f.Tag -ne 'ok') {
    L 'skipped by the user - asking again at the next sign-in'
    New-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce' -Name 'PUPPYOS Auto sign-in' -PropertyType String -Force `
        -Value ('powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}"' -f (Join-Path $Root 'Setup-AutoSignIn.ps1')) | Out-Null
}
