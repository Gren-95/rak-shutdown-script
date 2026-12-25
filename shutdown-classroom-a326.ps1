# Window with one shutdown button for each computer in classroom A326.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$Room = 'A326'
$ComputerCount = 17
$ButtonLabels = @{ 'A326-13' = 'A326-13 Efe' }

$ShutdownDelaySeconds = 60
$ShutdownMessage = 'Your work is really going to miss you!'

$ButtonsPerRow = 6
$ButtonWidth = 100
$ButtonHeight = 23
$RowSpacing = 25
$GridLeft = 75
$GridTop = 200

function Get-ComputerName {
    param([int]$Number)

    '{0}-{1:d2}' -f $Room, $Number
}

function Stop-ClassroomComputer {
    param([string]$ComputerName)

    shutdown /m "\\$ComputerName" /S /f /c $ShutdownMessage /t $ShutdownDelaySeconds
}

function Stop-AllClassroomComputers {
    $answer = [System.Windows.Forms.MessageBox]::Show('Are you sure you want to do this?', 'Status', 4)
    if ($answer -ne 'Yes') { return }

    foreach ($number in 1..$ComputerCount) {
        Stop-ClassroomComputer -ComputerName (Get-ComputerName -Number $number)
    }
}

function Add-Button {
    param(
        $Form,
        [string]$Text,
        [System.Drawing.Point]$Location,
        [System.Drawing.Size]$Size,
        [scriptblock]$OnClick
    )

    $button = New-Object System.Windows.Forms.Button
    $button.Text = $Text
    $button.Location = $Location
    $button.Size = $Size
    if ($OnClick) { $button.Add_Click($OnClick) }
    $Form.Controls.Add($button)
    $button
}

function Add-ComputerButton {
    param($Form, [int]$Number)

    $computerName = Get-ComputerName -Number $Number
    $label = if ($ButtonLabels[$computerName]) { $ButtonLabels[$computerName] } else { $computerName }
    $column = ($Number - 1) % $ButtonsPerRow
    $row = [math]::Floor(($Number - 1) / $ButtonsPerRow)
    $location = New-Object System.Drawing.Point(($GridLeft + $column * $ButtonWidth), ($GridTop + $row * $RowSpacing))
    $size = New-Object System.Drawing.Size($ButtonWidth, $ButtonHeight)

    # The button remembers its own computer, so one click handler works for all of them.
    $button = Add-Button -Form $Form -Text $label -Location $location -Size $size -OnClick {
        Stop-ClassroomComputer -ComputerName $this.Tag
    }
    $button.Tag = $computerName
}

function New-ShutdownForm {
    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'Shutdown Script'
    $form.Size = New-Object System.Drawing.Size(750, 500)
    $form.StartPosition = 'CenterScreen'
    $form.TopMost = $true
    $form.MinimizeBox = $false
    $form.MaximizeBox = $false

    $title = New-Object System.Windows.Forms.Label
    $title.Text = "Hackerman $(whoami)"
    $title.Location = New-Object System.Drawing.Point(75, 50)
    $title.AutoSize = $true
    $title.Font = New-Object System.Drawing.Font('Arial', 25, [System.Drawing.FontStyle]::Bold)
    $form.Controls.Add($title)

    foreach ($number in 1..$ComputerCount) {
        Add-ComputerButton -Form $form -Number $number
    }

    $wideButton = New-Object System.Drawing.Size(300, 30)
    $null = Add-Button -Form $form -Text 'Destroy productivity!!!' -Location (New-Object System.Drawing.Point(75, 300)) -Size $wideButton -OnClick { Stop-AllClassroomComputers }
    $null = Add-Button -Form $form -Text 'COUNTER!!!!' -Location (New-Object System.Drawing.Point(375, 300)) -Size $wideButton -OnClick { shutdown /a }

    $closeButton = Add-Button -Form $form -Text 'Close' -Location (New-Object System.Drawing.Point(75, 400)) -Size (New-Object System.Drawing.Size($ButtonWidth, $ButtonHeight))
    $closeButton.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $form.AcceptButton = $closeButton

    $form
}

$null = (New-ShutdownForm).ShowDialog()
