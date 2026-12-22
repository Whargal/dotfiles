<#
.SYNOPSIS
    Bootstrap script: installs apps via winget, clones/updates dotfiles from GitHub,
    and symlinks the Neovim config to the dotfiles repo.

.NOTES
    - Run this from a PowerShell prompt (not cmd.exe).
    - Creating symlinks requires either:
        a) Running PowerShell as Administrator, OR
        b) Windows Developer Mode enabled (Settings > Privacy & Security > For Developers)
    - Safe to re-run: it pulls instead of re-cloning, and replaces an existing symlink.
#>

# ---------------------------------------------------------------------------
# CONFIG - edit these to match what you want
# ---------------------------------------------------------------------------

$Apps = @(
    "Microsoft.PowerToys"
    "Microsoft.WindowsTerminal"
    "Neovim.Neovim"
    "Git.Git"
    "Nushell.Nushell"
    "Starship.Starship"
    "BurntSushi.ripgrep.MSVC"
    "cURL.cURL" 
    "tree-sitter.tree-sitter-cli"
    "Microsoft.DotNet.SDK.10"
    "Microsoft.VCRedist.2015+.x64"
    "Microsoft Visual C++ v14 Redistributable (x86)"
    # Add more winget IDs here. Find them with: winget search <name>
)

$DefaultDotfilesRepoUrl = "git@github.com-whargal:Whargal/dotfiles.git"
$DefaultDotfilesDir     = Join-Path $HOME "projects\dotfiles\Whargal"
 
# ---------------------------------------------------------------------------
# Prompt for values (press Enter to accept the default shown in brackets)
# ---------------------------------------------------------------------------
 
function Read-HostWithDefault($prompt, $default) {
    $response = Read-Host "$prompt [$default]"
    if ([string]::IsNullOrWhiteSpace($response)) {
        return $default
    }
    return $response
}
 
$DotfilesRepoUrl = Read-HostWithDefault "Dotfiles repo URL" $DefaultDotfilesRepoUrl
$DotfilesDir     = Read-HostWithDefault "Dotfiles local path" $DefaultDotfilesDir
$SkipPackagesInstall     = Read-HostWithDefault "Skip packages install" "n"
 
$NvimConfigSource = Join-Path $DotfilesDir "nvim"
$NvimConfigTarget  = Join-Path $env:LOCALAPPDATA "nvim"
$NushellConfigSource = Join-Path $DotfilesDir "nushell"
$NushellConfigTarget = Join-Path $env:APPDATA "nushell"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

function Test-IsAdmin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-DevModeEnabled {
    $key = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock"
    try {
        return (Get-ItemProperty -Path $key -Name AllowDevelopmentWithoutDevLicense -ErrorAction Stop).AllowDevelopmentWithoutDevLicense -eq 1
    } catch {
        return $false
    }
}

function Write-Step($msg) {
    Write-Host "`n==> $msg" -ForegroundColor Cyan
}

function Set-InstructionSymlink($LinkPath, $TargetPath) {
    if (-not (Test-Path -LiteralPath $TargetPath -PathType Leaf)) {
        Write-Host "Instruction source not found: $TargetPath" -ForegroundColor Red
        exit 1
    }

    $targetFullPath = [System.IO.Path]::GetFullPath($TargetPath)
    $parent = Split-Path -Parent $LinkPath
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    $existing = Get-Item -LiteralPath $LinkPath -Force -ErrorAction SilentlyContinue
    if ($null -ne $existing -and $existing.LinkType -eq "SymbolicLink") {
        $linkTarget = [string]$existing.Target
        if ($linkTarget -and -not [System.IO.Path]::IsPathRooted($linkTarget)) {
            $linkTarget = Join-Path (Split-Path -Parent $LinkPath) $linkTarget
        }
        if ($linkTarget -and [string]::Equals([System.IO.Path]::GetFullPath($linkTarget), $targetFullPath, [StringComparison]::OrdinalIgnoreCase)) {
            Write-Host "Already linked $LinkPath -> $targetFullPath" -ForegroundColor Green
            return
        }
    }

    $timestamp = Get-Date -Format "yyyyMMdd-HHmmssfff"
    $stagingPath = "$LinkPath.link-$timestamp"
    try {
        New-Item -ItemType SymbolicLink -Path $stagingPath -Target $targetFullPath -ErrorAction Stop | Out-Null
    } catch {
        Write-Host "Could not create instruction symlink at $LinkPath. Enable Developer Mode or run as Administrator." -ForegroundColor Red
        return
    }

    $backupPath = $null
    try {
        if ($null -ne $existing) {
            $backupPath = "$LinkPath.bak-$timestamp"
            $suffix = 1
            while (Test-Path -LiteralPath $backupPath) {
                $backupPath = "$LinkPath.bak-$timestamp-$suffix"
                $suffix++
            }
            Move-Item -LiteralPath $LinkPath -Destination $backupPath -ErrorAction Stop
            Write-Host "Backed up existing path to $backupPath" -ForegroundColor Yellow
        }

        Move-Item -LiteralPath $stagingPath -Destination $LinkPath -ErrorAction Stop
        Write-Host "Linked $LinkPath -> $targetFullPath" -ForegroundColor Green
    } catch {
        if ($backupPath -and (Test-Path -LiteralPath $backupPath) -and -not (Test-Path -LiteralPath $LinkPath)) {
            Move-Item -LiteralPath $backupPath -Destination $LinkPath -ErrorAction SilentlyContinue
        }
        Remove-Item -LiteralPath $stagingPath -Force -ErrorAction SilentlyContinue
        throw
    }
}

# ---------------------------------------------------------------------------
# 0. Pre-flight check for symlink capability
# ---------------------------------------------------------------------------

if (-not (Test-IsAdmin) -and -not (Test-DevModeEnabled)) {
    Write-Host "WARNING: Symlink creation will likely fail." -ForegroundColor Yellow
    Write-Host "Either re-run this script as Administrator, or enable Developer Mode:" -ForegroundColor Yellow
    Write-Host "  Settings > Privacy & Security > For Developers > Developer Mode`n" -ForegroundColor Yellow
}

# ---------------------------------------------------------------------------
# 1. Install apps via winget
# ---------------------------------------------------------------------------

if ($SkipPackagesInstall -ne "y") {
  Write-Step "Installing apps via winget"

  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
      Write-Host "winget not found. Install 'App Installer' from the Microsoft Store, then re-run." -ForegroundColor Red
      exit 1
  }
  
  foreach ($app in $Apps) {
      Write-Host "Installing $app..."
      winget install --id $app --silent --accept-package-agreements --accept-source-agreements -e
  }
}

# ---------------------------------------------------------------------------
# 2. Clone or update dotfiles repo
# ---------------------------------------------------------------------------

Write-Step "Syncing dotfiles repo"

$projectsDir = Split-Path $DotfilesDir -Parent
if (-not (Test-Path $projectsDir)) {
    New-Item -ItemType Directory -Path $projectsDir -Force | Out-Null
}

if (Test-Path (Join-Path $DotfilesDir ".git")) {
    Write-Host "Repo already exists at $DotfilesDir, pulling latest..."
    git -C $DotfilesDir pull
} else {
    Write-Host "Cloning $DotfilesRepoUrl into $DotfilesDir..."
    git clone $DotfilesRepoUrl $DotfilesDir
}

# ---------------------------------------------------------------------------
# 3. Symlink nvim config
# ---------------------------------------------------------------------------

Write-Step "Linking Neovim config"

if (-not (Test-Path $NvimConfigSource)) {
    Write-Host "Source not found: $NvimConfigSource" -ForegroundColor Red
    Write-Host "Check that your dotfiles repo has an 'nvim' folder." -ForegroundColor Red
    exit 1
}

if (Test-Path $NvimConfigTarget) {
    $existing = Get-Item $NvimConfigTarget -Force
    if ($existing.LinkType -eq "SymbolicLink") {
        Write-Host "Existing symlink found, removing it..."
        Remove-Item $NvimConfigTarget -Force
    } else {
        Write-Host "A real (non-symlink) folder/file already exists at $NvimConfigTarget" -ForegroundColor Yellow
        $backup = "$NvimConfigTarget.bak"
        Write-Host "Backing it up to $backup"
        Move-Item $NvimConfigTarget $backup -Force
    }
}

New-Item -ItemType SymbolicLink -Path $NvimConfigTarget -Target $NvimConfigSource | Out-Null
Write-Host "Linked $NvimConfigTarget -> $NvimConfigSource" -ForegroundColor Green

Write-Step "Done!"


# ---------------------------------------------------------------------------
# 3. Symlink nushell config
# ---------------------------------------------------------------------------

Write-Step "Linking Neovim config"

if (-not (Test-Path $NushellConfigSource)) {
    Write-Host "Source not found: $NushellConfigSource" -ForegroundColor Red
    Write-Host "Check that your dotfiles repo has an 'nushell' folder." -ForegroundColor Red
    exit 1
}

if (Test-Path $NushellConfigTarget) {
    $existing = Get-Item $NushellConfigTarget -Force
    if ($existing.LinkType -eq "SymbolicLink") {
        Write-Host "Existing symlink found, removing it..."
        Remove-Item $NushellConfigTarget -Force
    } else {
        Write-Host "A real (non-symlink) folder/file already exists at $NushellConfigTarget" -ForegroundColor Yellow
        $backup = "$NushellConfigTarget.bak"
        Write-Host "Backing it up to $backup"
        Move-Item $NushellConfigTarget $backup -Force
    }
}

New-Item -ItemType SymbolicLink -Path $NushellConfigTarget -Target $NushellConfigSource | Out-Null
Write-Host "Linked $NushellConfigTarget -> $NushellConfigSource" -ForegroundColor Green

Write-Step "Done!"


# ---------------------------------------------------------------------------
# 4. Link shared agent instructions
# ---------------------------------------------------------------------------

Write-Step "Linking shared agent instructions"

$AgentInstructionsSource = Join-Path $DotfilesDir "agents\AGENTS.md"
$CopilotInstructionsTarget = Join-Path $HOME ".copilot\copilot-instructions.md"
$OpenCodeInstructionsTarget = Join-Path $HOME ".config\opencode\AGENTS.md"

Set-InstructionSymlink $CopilotInstructionsTarget $AgentInstructionsSource
Set-InstructionSymlink $OpenCodeInstructionsTarget $AgentInstructionsSource


# ---------------------------------------------------------------------------
# 5. Misc 
# ---------------------------------------------------------------------------

git config --global core.editor "nvim"
