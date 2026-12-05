Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle InlineView

# Emacs-style keybindings
Set-PSReadLineOption -EditMode Emacs
Set-PSReadLineOption -BellStyle None
Set-PSReadLineKeyHandler -Key Ctrl+spacebar -Function SetMark

# Oh-my-posh
oh-my-posh init pwsh --config 'atomicbit' | Invoke-Expression

# FZF binds
Import-Module PSFzf
Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t'
Set-PsFzfOption	-PSReadlineChordReverseHistory 'Ctrl+r'
Set-PsFzfOption	-PSReadlineChordSetLocation 'Alt+c'
$env:FZF_DEFAULT_OPTS = "--height 40% --layout=reverse --border"

# my notes fucntion
function notes {
    param(
	[Parameter(ValueFromRemainingArguments = $true)]
	[string[]]$Query
    )

    $inputText = ($Query -join ' ').Trim()

    if ([string]::IsNullOrWhiteSpace($inputText)) {
	$pattern = '^(\*+|#\+TITLE:)'
    }
    elseif ($inputText -match '^:[a-zA-Z0-9_@#%-]+:$') {
	$pattern = '^(\*+.*|#\+FILETAGS:.*)' + [regex]::Escape($inputText)
    }
    elseif ($inputText -match '^[a-zA-Z0-9 _-]+$') {
	$pattern = '^(\*+|#\+TITLE:).*' + [regex]::Escape($inputText)
    }
    else {
	Write-Host "Error: Invalid search '$inputText'. Use plain text, :tag:, or leave blank." -ForegroundColor Red
	return
    }

    $match = Get-ChildItem -Path "C:\Users\PRATIK\notes" -Recurse -File -Include "*.org", "*.txt", "*.md" |
	Select-String -Pattern $pattern |
	ForEach-Object { "$($_.Path)|$($_.LineNumber)|$($_.Line.Trim())" } |
	fzf --delimiter='\|' --with-nth=2.. `
	    --preview='cmd /c type {1}' `
	    --preview-window='right:60%:wrap:+{2}-5'

    if ($match) {
	$file, $line, $rest = $match -split '\|', 3
	$unixPath = $file -replace '\\', '/'
	$emacsBin = "C:\msys64\ucrt64\bin"
	if ($env:PATH -notlike "*$emacsBin*") { $env:PATH = "$emacsBin;$env:PATH" }
	& "$emacsBin\emacsclientw.exe" --alternate-editor= -c -n -F '((visibility . t))' "+$line" "$unixPath"
    }
}
