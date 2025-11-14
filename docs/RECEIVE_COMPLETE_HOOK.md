# Receive Complete Script Hook

## Overview

LocalSend now supports executing a custom shell script after successfully receiving files. This feature allows you to automate tasks such as:
- Moving received files to a specific directory
- Sending notifications
- Processing files automatically
- Logging received files
- Integrating with other applications

## Configuration

### Setting the Script Path

The script path can be configured in the LocalSend settings:

1. Go to Settings
2. Find the "Receive Complete Script" option (in advanced settings)
3. Enter the full path to your shell script
4. Make sure the script is executable (on Linux/macOS: `chmod +x /path/to/script.sh`)

### Script Execution

When files are successfully received:
- The script will be called with each received file's **full path** as a command-line argument
- The script runs **asynchronously** and does not block the UI
- The script is **only executed if there are no errors** during file reception

## Example Scripts

### Basic Example (Linux/macOS)

```bash
#!/bin/bash

# Print received files
echo "LocalSend: Files received at $(date)"
for file in "$@"; do
    echo "Received: $file"
done
```

### Move Files to a Specific Directory

```bash
#!/bin/bash

DEST_DIR="$HOME/LocalSend_Received"
mkdir -p "$DEST_DIR"

for file in "$@"; do
    filename=$(basename "$file")
    mv "$file" "$DEST_DIR/$filename"
    echo "Moved $filename to $DEST_DIR"
done
```

### Send Desktop Notification (Linux)

```bash
#!/bin/bash

file_count=$#
notify-send "LocalSend" "Received $file_count file(s)"

for file in "$@"; do
    echo "Received: $file"
done
```

### Windows PowerShell Example

```powershell
# Save as receive_complete.ps1

param([string[]]$FilePaths)

Write-Host "LocalSend: Files received at $(Get-Date)"
Write-Host "Number of files: $($FilePaths.Count)"

foreach ($file in $FilePaths) {
    Write-Host "Received: $file"
}

# Example: Move to a specific folder
# $destDir = "$env:USERPROFILE\LocalSend_Received"
# New-Item -ItemType Directory -Force -Path $destDir
# foreach ($file in $FilePaths) {
#     Move-Item -Path $file -Destination $destDir
# }
```

### Windows Batch Example

```batch
@echo off
echo LocalSend: Files received at %date% %time%
echo Number of files: %*

:loop
if "%~1"=="" goto end
echo Received: %~1
shift
goto loop

:end
```

## Script Permissions

### Linux/macOS

Make your script executable:
```bash
chmod +x /path/to/your/script.sh
```

### Windows

For PowerShell scripts, you may need to adjust the execution policy:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

## Troubleshooting

### Script Not Running

1. **Check the script path**: Ensure the path in settings is correct and absolute
2. **Check permissions**: The script must be executable (Linux/macOS)
3. **Check logs**: Look at the LocalSend logs for any error messages
4. **Test manually**: Run your script manually with test file paths to ensure it works

### Script Errors

- If your script exits with a non-zero exit code, it will be logged as an error
- Check stderr output in the LocalSend logs
- Test your script thoroughly before using it

## Security Considerations

- **Only use scripts you trust** - the script will run with your user permissions
- **Validate input**: If your script performs operations based on file paths, ensure proper validation
- **Be careful with file operations**: Test move/delete operations carefully to avoid data loss

## Example Use Cases

1. **Automatic organization**: Sort received files into folders by type or date
2. **Cloud backup**: Automatically upload received files to cloud storage
3. **Media processing**: Convert images, videos, or documents automatically
4. **Integration**: Trigger actions in other applications when files are received
5. **Logging**: Keep a detailed log of all received files
6. **Security scanning**: Run antivirus scans on received files

## See Also

- Example script: `scripts/example_receive_complete.sh`
- LocalSend documentation: https://localsend.org/
