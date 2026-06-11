Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$form = New-Object System.Windows.Forms.Form
$form.Text = "OVPN Profiler"
$form.Size = New-Object System.Drawing.Size(420,440)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false
$form.BackColor = [System.Drawing.Color]::White

$fontBold = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
$fontNormal = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Regular)

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = "OVPN Profile Generator"
$lblTitle.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$lblTitle.Location = New-Object System.Drawing.Point(20, 15)
$lblTitle.Size = New-Object System.Drawing.Size(360, 30)
$lblTitle.ForeColor = [System.Drawing.Color]::DarkBlue
$form.Controls.Add($lblTitle)

$lblOrg = New-Object System.Windows.Forms.Label
$lblOrg.Text = "Organization:"
$lblOrg.Location = New-Object System.Drawing.Point(20, 50)
$lblOrg.Font = $fontNormal
$form.Controls.Add($lblOrg)

$cmbOrg = New-Object System.Windows.Forms.ComboBox
$cmbOrg.Location = New-Object System.Drawing.Point(20, 70)
$cmbOrg.Size = New-Object System.Drawing.Size(360, 25)
$cmbOrg.DropDownStyle = "DropDownList"
$cmbOrg.Font = $fontNormal
$form.Controls.Add($cmbOrg)

$lblProf = New-Object System.Windows.Forms.Label
$lblProf.Text = "Profile:"
$lblProf.Location = New-Object System.Drawing.Point(20, 105)
$lblProf.Font = $fontNormal
$form.Controls.Add($lblProf)

$cmbProf = New-Object System.Windows.Forms.ComboBox
$cmbProf.Location = New-Object System.Drawing.Point(20, 125)
$cmbProf.Size = New-Object System.Drawing.Size(360, 25)
$cmbProf.DropDownStyle = "DropDownList"
$cmbProf.Font = $fontNormal
$form.Controls.Add($cmbProf)

$lblKey = New-Object System.Windows.Forms.Label
$lblKey.Text = "Import Key:"
$lblKey.Location = New-Object System.Drawing.Point(20, 160)
$lblKey.Size = New-Object System.Drawing.Size(360, 20)
$lblKey.Font = $fontNormal
$form.Controls.Add($lblKey)

$txtKey = New-Object System.Windows.Forms.TextBox
$txtKey.Location = New-Object System.Drawing.Point(20, 180)
$txtKey.Size = New-Object System.Drawing.Size(360, 25)
$txtKey.Font = $fontNormal
$form.Controls.Add($txtKey)

$lblUser = New-Object System.Windows.Forms.Label
$lblUser.Text = "New Username:"
$lblUser.Location = New-Object System.Drawing.Point(20, 215)
$lblUser.Size = New-Object System.Drawing.Size(360, 20)
$lblUser.Font = $fontNormal
$form.Controls.Add($lblUser)

$txtUser = New-Object System.Windows.Forms.TextBox
$txtUser.Location = New-Object System.Drawing.Point(20, 235)
$txtUser.Size = New-Object System.Drawing.Size(360, 25)
$txtUser.Font = $fontNormal
$form.Controls.Add($txtUser)

$lblPass = New-Object System.Windows.Forms.Label
$lblPass.Text = "New Password:"
$lblPass.Location = New-Object System.Drawing.Point(20, 270)
$lblPass.Size = New-Object System.Drawing.Size(360, 20)
$lblPass.Font = $fontNormal
$form.Controls.Add($lblPass)

$txtPass = New-Object System.Windows.Forms.TextBox
$txtPass.Location = New-Object System.Drawing.Point(20, 290)
$txtPass.Size = New-Object System.Drawing.Size(360, 25)
$txtPass.PasswordChar = "*"
$txtPass.Font = $fontNormal
$form.Controls.Add($txtPass)

$btnGen = New-Object System.Windows.Forms.Button
$btnGen.Text = "Generate Profile"
$btnGen.Location = New-Object System.Drawing.Point(20, 335)
$btnGen.Size = New-Object System.Drawing.Size(360, 45)
$btnGen.BackColor = [System.Drawing.Color]::FromArgb(59, 130, 246)
$btnGen.ForeColor = [System.Drawing.Color]::White
$btnGen.Font = $fontBold
$btnGen.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnGen.FlatAppearance.BorderSize = 0
$form.Controls.Add($btnGen)

# Logic
$currentDir = $PSScriptRoot
if ([string]::IsNullOrEmpty($currentDir)) {
    $currentDir = [System.IO.Path]::GetDirectoryName([System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName)
}

$profilesPath = Join-Path $currentDir "profiles"
$outPath = Join-Path $currentDir "Output"

if (-not (Test-Path $outPath)) { 
    New-Item -ItemType Directory -Path $outPath | Out-Null 
}

$global:orgs = @{}

if (Test-Path $profilesPath) {
    $dirs = Get-ChildItem -Path $profilesPath -Directory
    foreach ($dir in $dirs) {
        $files = Get-ChildItem -Path $dir.FullName -Filter "*.ovpn"
        if ($files.Count -gt 0) {
            $global:orgs[$dir.Name] = $files
            $cmbOrg.Items.Add($dir.Name) | Out-Null
        }
    }
}

if ($cmbOrg.Items.Count -eq 0) {
    [System.Windows.Forms.MessageBox]::Show("No organizations with .ovpn files found in 'profiles' directory.`nPlease add profile folders and restart the program.", "Warning", 0, [System.Windows.Forms.MessageBoxIcon]::Warning)
}

$cmbOrg.add_SelectedIndexChanged({
    $cmbProf.Items.Clear()
    $cmbProf.Text = ""
    $txtKey.Text = ""
    $selectedOrg = $cmbOrg.SelectedItem
    $files = $global:orgs[$selectedOrg]
    if ($null -ne $files) {
        foreach ($f in $files) {
            $cmbProf.Items.Add($f.Name) | Out-Null
        }
        if ($files.Count -eq 1) {
            $cmbProf.SelectedIndex = 0
        }
    }
})

$cmbProf.add_SelectedIndexChanged({
    if ([string]::IsNullOrWhiteSpace($cmbProf.SelectedItem)) {
        $txtKey.Text = ""
        return
    }
    
    # Pre-fill Import Key if it exists in the filename
    $profName = $cmbProf.SelectedItem
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($profName)
    $parts = $baseName -split "_"
    
    if ($parts.Length -ge 3) { 
        $txtKey.Text = $parts[-1]
    } else {
        $txtKey.Text = ""
    }
})

$btnGen.add_Click({
    if ([string]::IsNullOrWhiteSpace($cmbOrg.SelectedItem) -or [string]::IsNullOrWhiteSpace($cmbProf.SelectedItem)) {
        [System.Windows.Forms.MessageBox]::Show("Please select an organization and a profile.", "Error", 0, [System.Windows.Forms.MessageBoxIcon]::Error)
        return
    }
    if ([string]::IsNullOrWhiteSpace($txtUser.Text) -or [string]::IsNullOrWhiteSpace($txtPass.Text)) {
        [System.Windows.Forms.MessageBox]::Show("Please enter the new username and password.", "Error", 0, [System.Windows.Forms.MessageBoxIcon]::Error)
        return
    }
    
    try {
        $org = $cmbOrg.SelectedItem
        $profName = $cmbProf.SelectedItem
        
        # Get actual file object
        $filesList = $global:orgs[$org]
        $file = $null
        foreach ($f in $filesList) {
            if ($f.Name -eq $profName) { $file = $f; break }
        }
        
        $content = Get-Content $file.FullName -Raw
        
        $key = $txtKey.Text.Trim()
        $username = $txtUser.Text.Trim()
        $password = $txtPass.Text
        
        $newAuth = "<auth-user-pass>`r`n${username}`r`n${password}`r`n</auth-user-pass>"
        
        # Replace auth block via regex
        $regex = [regex]"(?is)<auth-user-pass>.*?</auth-user-pass>"
        if ($regex.IsMatch($content)) {
            $content = $regex.Replace($content, $newAuth)
        } else {
            $content += "`r`n$newAuth`r`n"
        }
        
        $keyPart = if ([string]::IsNullOrWhiteSpace($key)) { "" } else { "-$key" }
        $newFileName = "$org-$username$keyPart.ovpn"
        $newFilePath = Join-Path $outPath $newFileName
        
        # English texts so UTF8 encoding works safely on all systems
        [System.IO.File]::WriteAllText($newFilePath, $content, [System.Text.Encoding]::UTF8)
        
        [System.Windows.Forms.MessageBox]::Show("Profile successfully saved to Output folder:`n$newFileName", "Success", 0, [System.Windows.Forms.MessageBoxIcon]::Information)
        
        # Open output folder
        Invoke-Item $outPath
    } catch {
        [System.Windows.Forms.MessageBox]::Show("An error occurred:`n$($_.Exception.Message)", "Error", 0, [System.Windows.Forms.MessageBoxIcon]::Error)
    }
})

$form.ShowDialog() | Out-Null
