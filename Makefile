# Makefile for installing Amazon Corretto 17 (OpenJDK), latest version of Node.js 22 (via NVM), and Red5 Server 1.3.25
# Supports both Linux and Windows (with Git Bash, Cygwin, or WSL)

# Default to Linux or Windows based on the environment
UNAME_S := $(shell uname -s)
ifeq ($(OS),Windows_NT)
SHELL := powershell.exe
.SHELLFLAGS := -NoProfile -ExecutionPolicy Bypass -Command
export PSModulePath := C:\Windows\System32\WindowsPowerShell\v1.0\Modules
endif
CORRETTO_VERSION := 17
NVM_RELEASE_API := https://api.github.com/repos/nvm-windows/nvm/releases/latest
NVM_INSTALLER_PATTERN := nvm-*-x64-setup.exe
NVM_SIGNER := Author Software Inc.
RED5_VERSION := 1.3.25
RED5_FILENAME := red5-server-${RED5_VERSION}.zip

.PHONY: help all install install-jdk install-node install-red5

# Help target to display usage instructions
help:
	@echo "Usage:"
	@echo "  make all          - Install Amazon Corretto 17, latest Node.js 22, and Red5 Server 1.3.25 and run OpenToonix"
	@echo "  make install-jdk  - Install Amazon Corretto 17 (OpenJDK)"
	@echo "  make install-node - Install latest Node.js 22 using NVM"
	@echo "  make install-red5 - Download Red5 Server 1.3.25"
	@echo "  make help         - Show this help message"

# Install necessary components for both Linux and Windows and run a OpenToonix instance
all: install

# Install Amazon Corretto 17 (OpenJDK), latest Node.js 22, and Red5 Server 1.3.25
install: install-jdk install-node install-red5

# Install Amazon Corretto 17 (OpenJDK)
install-jdk:
ifeq ($(OS),Windows_NT)
	@echo "Installing Amazon Corretto 17 (Windows)..."
	curl.exe -fLO "https://corretto.aws/downloads/latest/amazon-corretto-$(CORRETTO_VERSION)-x64-windows-jdk.msi"
	@$$process = Start-Process -FilePath 'msiexec.exe' -ArgumentList '/i', 'amazon-corretto-$(CORRETTO_VERSION)-x64-windows-jdk.msi', '/qn', '/norestart' -Wait -PassThru; if ($$process.ExitCode -ne 0) { throw 'Amazon Corretto 17 installation failed with exit code ' + $$process.ExitCode }
	@echo "Amazon Corretto 17 installed (Windows)."
else
	@if [ "$(UNAME_S)" = "Linux" ]; then \
		echo "Installing Amazon Corretto 17 (Linux)..."; \
		sudo apt-get update && sudo apt-get install -y wget apt-transport-https; \
		wget -O- https://apt.corretto.aws/corretto.key | sudo gpg --dearmor -o /usr/share/keyrings/corretto-keyring.gpg; \
		echo "deb [signed-by=/usr/share/keyrings/corretto-keyring.gpg] https://apt.corretto.aws stable main" | sudo tee /etc/apt/sources.list.d/corretto.list; \
		sudo apt-get update && sudo apt-get install -y java-17-amazon-corretto-jdk; \
		echo "Amazon Corretto 17 installed (Linux)."; \
	fi
endif

# Install latest Node.js 22 using NVM
install-node:
ifeq ($(OS),Windows_NT)
	@echo "Installing NVM for Windows..."
	@$$release = Invoke-RestMethod -Uri '$(NVM_RELEASE_API)'; $$asset = $$release.assets | Where-Object { $$_.name -like '$(NVM_INSTALLER_PATTERN)' } | Select-Object -First 1; if (!$$asset) { throw 'No x64 NVM setup installer found in the latest release' }; if ($$asset.digest -notmatch '^sha256:([0-9a-fA-F]{64})$$') { throw 'No SHA-256 digest provided for the NVM installer' }; $$expectedHash = $$Matches[1]; Invoke-WebRequest -Uri $$asset.browser_download_url -OutFile $$asset.name; $$sha256 = [System.Security.Cryptography.SHA256]::Create(); $$stream = [System.IO.File]::OpenRead([System.IO.Path]::GetFullPath($$asset.name)); $$actualHash = [System.BitConverter]::ToString($$sha256.ComputeHash($$stream)).Replace('-', '').ToLowerInvariant(); $$stream.Dispose(); $$sha256.Dispose(); if ($$actualHash -ne $$expectedHash.ToLowerInvariant()) { throw 'SHA-256 verification failed for the NVM installer' }; $$signature = Get-AuthenticodeSignature -FilePath $$asset.name; if ($$signature.Status -ne 'Valid') { throw 'Authenticode signature verification failed for the NVM installer: ' + $$signature.Status }; if ($$signature.SignerCertificate.Subject -notlike '*$(NVM_SIGNER)*') { throw 'NVM installer is not signed by $(NVM_SIGNER)' }; Start-Process -FilePath ('./' + $$asset.name) -ArgumentList '/SILENT','/NORESTART','/SUPPRESSMSGBOXES' -Wait
	@echo "NVM for Windows installed."
	@echo "Installing latest Node.js 22.x using NVM (Windows)..."
	@cmd /C "set PATH=%PATH%;%LOCALAPPDATA%\Author Software\nvm;C:\Program Files\nvm;C:\Program Files\nodejs && nvm install 22 && nvm use 22"
	@echo "Latest Node.js 22.x installed (Windows)."
else
	@if [ "$(UNAME_S)" = "Linux" ]; then \
		echo "Installing NVM (Linux)..."; \
		curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash; \
		export NVM_DIR="$$HOME/.nvm"; \
		[ -s "$$NVM_DIR/nvm.sh" ] && . "$$NVM_DIR/nvm.sh"; \
		echo "Installing latest Node.js 22.x using NVM..."; \
		nvm install 22; \
		nvm alias default 22; \
		nvm use default; \
		echo "Latest Node.js 22.x installed (Linux)."; \
	fi
endif

# Download Red5 Server 1.3.25
install-red5:
ifeq ($(OS),Windows_NT)
	@echo "Downloading Red5 Server $(RED5_VERSION) (Windows)..."
	curl.exe -fLO "https://github.com/Red5/red5-server/releases/download/v$(RED5_VERSION)/$(RED5_FILENAME)"
	@echo "Red5 Server $(RED5_VERSION) downloaded (Windows)."
else
	@if [ "$(UNAME_S)" = "Linux" ]; then \
		echo "Downloading Red5 Server $(RED5_VERSION) (Linux)..."; \
		wget "https://github.com/Red5/red5-server/releases/download/v$(RED5_VERSION)/$(RED5_FILENAME)"; \
		echo "Red5 Server $(RED5_VERSION) downloaded (Linux)."; \
	fi
endif
