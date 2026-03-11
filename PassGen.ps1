# Password Generator
# modified from: https://www.itprotoday.com/powershell/powershell-how-to-generate-a-random-password-revised-script-
$iconPath = "C:\users\kwillis\desktop\tbi-1.ico"
#Set this to the folder where the word lists are located.
$WordListLocation = "C:\users\kwillis\desktop\"


<#

Character Set Codes
1               Phonectic Alphabet
2               7,000 Word List
3               PGP List
#>

Function Generate-Password {
Param([Int]$CharacterSet)
If ($CharacterSet -eq 0){
$list = $WordListLocation +"PhoneticAlpha.txt"
}
If ($CharacterSet -eq 1){
$list = $WordListLocation + "wordlist.txt"
}
If ($CharacterSet -eq 2){
$list = $WordListLocation + "PGPList.txt"
}
write-host $list
    #This grabs 3 random words from your word list
    $WordList = Get-Content -Path $List | Sort-Object {Get-Random} | Select-Object -First 3
    $Delimiter = Get-Random -InputObject '!','@','#','$','%','^','&','*','(',')','?',':','/','.',';','+','='
    $Number1 = Get-Random -Minimum 10 -Maximum 99
    $Number2 = Get-Random -Minimum 10 -Maximum 99
    #Here we take the first two random words, then capitalize them and mash them together, to make a base password
    $Passphrase = ($WordList[0].substring(0,1).ToUpper()+$WordList[0].substring(1).ToLower()) + ($WordList[1].substring(0,1).ToUpper()+$WordList[1].substring(1).ToLower())
    #Now, if the base password is less than 12 characters long, we add a third random word and capitalize it before adding a special character and a 2 or 3 digit random number
    if ($Passphrase.length -lt 16){
    	$Passphrase += ($WordList[2].substring(0,1).ToUpper()+$WordList[2].substring(1).ToLower()) + $Delimiter + $Number1
    } else {
     #But, if it is at least 12 characters long, we just add a special character and a 2 digit random number
     $Passphrase += $Delimiter + $Number2
    }
Return $Passphrase
}
########End of Function######

#####  GUI Begins Here ####################
[void] [System.Reflection.Assembly]::LoadWithPartialName("System.Drawing")
[void] [System.Reflection.Assembly]::LoadWithPartialName("System.Windows.Forms") 

$Form = New-Object System.Windows.Forms.Form   
$Form.Size = New-Object System.Drawing.Size(460,280) 
$Icon = New-Object system.drawing.icon ($iconPath)
$Form.Icon = $Icon
$Form.text = “Password Generator”

$List = New-Object system.Windows.Forms.ComboBox
$List.text = “”
$List.width = 160
$List.autosize = $true
# Add the items in the dropdown list
@(‘Phonetic Alphabet’,’Word List’,'PGP List') | ForEach-Object {[void] $List.Items.Add($_)}
# Select the default value
$List.SelectedIndex = 0
$List.location = New-Object System.Drawing.Point(20,20)
$List.Font = ‘Microsoft Sans Serif,10’

#Catch changes to the list
$List.add_SelectedIndexChanged({
$selected = $List.SelectedIndex
write-host $selected
})
$Form.Controls.Add($List)

$ExitButton = New-Object System.Windows.Forms.Button
$ExitButton.Location = "320,210"
$ExitButton.Size = "100,25"
$ExitButton.Font = "Arial, 10"
$ExitButton.BackColor = "LightGray"
$ExitButton.Text = "Exit"
$ExitButton.add_Click({$Form.close()})
$Form.Controls.Add($ExitButton)

$ClipboardButton = New-Object System.Windows.Forms.Button
$ClipboardButton.Location = "130,210"
$ClipboardButton.Size = "130,25"
$ClipboardButton.Font = "Arial, 10"
$ClipboardButton.BackColor = "LightGray"
$ClipboardButton.Text = "Copy to Clipboard"
$ClipboardButton.add_Click({
                  $Passphrase=$OutputBox.Text.Substring(1)
                  Set-Clipboard -Value $Password})
$Form.Controls.Add($ClipboardButton)

$GenerateButton = New-Object System.Windows.Forms.Button
$GenerateButton.Location = "20,210"
$GenerateButton.Size = "100,25"
$GenerateButton.Font = "Arial, 10"
$GenerateButton.BackColor = "Red"
$GenerateButton.ForeColor = "White"
$GenerateButton.Text = "Generate"
$GenerateButton.add_Click({
                  $CharacterCode = $List.SelectedIndex
                  $Passphrase = Generate-Password -CharacterSet $CharacterCode
                # $OutputBox.Text = "`r`n" + $Passphrase
                 $OutputBox.Text = $Passphrase
                  })
$Form.Controls.Add($GenerateButton)

$PasswordLabel = New-Object System.Windows.Forms.Label
$PasswordLabel.Location = "20,65"
$PasswordLabel.Size = "500, 30"
$PasswordLabel.Font = "Arial,20"
$PasswordLabel.Text = "Password:"
$Form.Controls.Add($PasswordLabel)

$OutputBox = New-Object System.Windows.Forms.RichTextBox
$OutputBox.Location = New-Object System.Drawing.Size(20,100)
$OutputBox.Size = New-Object System.Drawing.Size(400,100)
$OutputBox.MultiLine = $True
$OutputBox.Font = "Arial,22"
$OutputBox.Text = "Click Generate"
$Form.Controls.Add($OutputBox)


$Form.Add_Shown({$Form.Activate()})
[void] $Form.ShowDialog()