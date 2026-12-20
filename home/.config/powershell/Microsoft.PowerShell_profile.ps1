Import-Module posh-git

$GitPromptSettings.DefaultPromptPrefix.Text = '[$((Get-History -Count 1).Id + 1)] '
$GitPromptSettings.DefaultPromptPrefix.ForegroundColor = [ConsoleColor]::DarkGray
$GitPromptSettings.DefaultPromptAbbreviateHomeDirectory = $true
