# PassPort

![logo](img/logo_bigger.png)

A secure, cross-platform password manager built with Go and Fyne. PassPort provides both a graphical user interface (GUI) and command-line interface (CLI) for managing encrypted passwords and sensitive information.

## Features

- **Secure Encryption**: AES encryption with PBKDF2 key derivation for maximum security
- **Cross-Platform**: Works on Windows, Linux, and macOS
- **Dual Interface**: 
  - Graphical User Interface (GUI) built with Fyne
  - Command-Line Interface (CLI) for terminal users
- **Master Password**: Single master password protects all stored credentials
- **Easy Installation**: Includes installers for Windows and a cross-platform install script for Linux/macOS
- **Customizable Theme**: Configurable application theme

## System Requirements

- Go 1.26.0 or later (for building from source)
- Windows 10+, Linux, or macOS 10.13+
- OpenGL support for GUI mode (Linux: `libgl1-mesa-dev xorg-dev libxinerama-dev libxrandr-dev libxcursor-dev libwayland-dev libxkbcommon-dev wayland-protocols`)

## Installation

### Windows

#### Using winget

The easiest way to install PassPort on Windows is using the Windows Package Manager:

```cmd
winget install Buct0r.PassPort
```

#### Using the Windows installers

The v1.0.1 release includes two Inno Setup installers:

- `PassPort-GUI-CLI-setup.exe` — installs both `passport.exe` and `passport-cli.exe`
- `PassPort-CLI-only-setup.exe` — installs only `passport-cli.exe`

Run the installer you want and follow the prompts. Both installers can add PassPort to `PATH`; the GUI installer can also create desktop and Start Menu shortcuts. Keeping `passport-cli.exe` next to `passport.exe` lets you use `passport --cli`.

#### Manual Installation

1. Download the `v1.0.1` release from the GitHub repository
2. Extract the executable to a folder of your choice
3. (Optional) Add the folder to your PATH environment variable for easy command-line access

#### Building from Source

1. Ensure Go 1.26.0+ is installed
2. Clone the repository:
   ```cmd
   git clone https://github.com/Buct0r/PassPort.git
   cd PassPort
   ```

3. Build the GUI version:
   ```cmd
   go build -o passport.exe ./src
    ```
    
4. Or build the CLI version:
    ```cmd
    go build -o passport-cli.exe ./cli
   ```

### Linux

#### Using the Install Script

The quickest way to install PassPort on Linux and macOS:

```bash
# Install CLI only (works on all platforms)
curl -fsSL https://raw.githubusercontent.com/Buct0r/PassPort/main/install.sh | bash

# Install GUI + CLI (Linux amd64 only)
curl -fsSL https://raw.githubusercontent.com/Buct0r/PassPort/main/install.sh | bash -s -- --gui
```

The script will:
- Auto-detect your OS and architecture
- Fetch the latest release from GitHub
- Install to `/usr/local/bin/` (uses `sudo` when needed)
- Verify GUI dependencies on Linux

For a custom install location:

```bash
curl -fsSL https://raw.githubusercontent.com/Buct0r/PassPort/main/install.sh | bash -s -- --prefix ~/.local
```

#### Using .deb or .rpm packages

Pre-built `.deb` (Debian/Ubuntu) and `.rpm` (Fedora/RHEL) packages are available on the [releases page](https://github.com/Buct0r/PassPort/releases).

```bash
# Debian/Ubuntu
sudo dpkg -i passport_*.deb
sudo apt install -f      # install dependencies

# Fedora/RHEL
sudo rpm -i passport-*.rpm
```

#### Using Nix / NixOS

The repository includes a flake with two packages:

- `passport` — GUI plus CLI (`passport-cli` is installed alongside `passport`, so `passport --cli` works)
- `passport-cli` — CLI only, without OpenGL/X11 dependencies

With flakes enabled, run either package without installing it:

```bash
nix run github:Buct0r/PassPort#passport
nix run github:Buct0r/PassPort#passport-cli
```

Install into your current Nix profile:

```bash
nix profile install github:Buct0r/PassPort#passport
# or CLI only
nix profile install github:Buct0r/PassPort#passport-cli
```

On NixOS, add the flake input and package to your system configuration:

```nix
{
  inputs.passport.url = "github:Buct0r/PassPort";

  outputs = { self, nixpkgs, passport }:
    let
      system = "x86_64-linux";
    in {
      nixosConfigurations.my-host = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ({ pkgs, ... }: {
            environment.systemPackages = [
              passport.packages.${system}.passport
              passport.packages.${system}.passport-cli
            ];
          })
        ];
      };
    };
}
```

Then rebuild:

```bash
sudo nixos-rebuild switch --flake .#my-host
```

PassPort writes `config.json`, `master.key`, and `SECRET` under `~/.config/passport/` when no existing config is found, so the Nix store stays read-only.

#### Building from Source

1. Ensure Go 1.26.0+ is installed
2. Clone the repository:
   ```bash
   git clone https://github.com/Buct0r/PassPort.git
   cd PassPort
   ```

3. Install dependencies (for GUI):
   ```bash
   sudo apt-get install libgl1-mesa-dev xorg-dev libxinerama-dev libxrandr-dev libxcursor-dev libwayland-dev libxkbcommon-dev wayland-protocols
   ```

4. Build the GUI version:
   ```bash
   go build -o passport ./src
    ```
    
5. Or build the CLI version:
    ```bash
    go build -o passport-cli ./cli
   ```

### macOS

#### Using the Install Script

The install script works on macOS for both CLI and GUI installs:

```bash
# Install CLI only (default)
curl -fsSL https://raw.githubusercontent.com/Buct0r/PassPort/main/install.sh | bash

# Install GUI + CLI
curl -fsSL https://raw.githubusercontent.com/Buct0r/PassPort/main/install.sh | bash -s -- --gui
```

#### Using Homebrew

The easiest way to install PassPort on macOS and Linux is using Homebrew:

```bash
brew tap Buct0r/PassPort
brew install PassPort
```

To install the CLI version only:

```bash
brew install PassPort --without-gui
```

#### Building from Source

1. Ensure Go 1.26.0+ is installed and Xcode Command Line Tools:
   ```bash
   xcode-select --install
   ```

2. Clone the repository:
   ```bash
   git clone https://github.com/Buct0r/PassPort.git
   cd PassPort
   ```

3. Build the GUI version:
   ```bash
   go build -o passport ./src
    ```
    
4. Or build the CLI version:
    ```bash
    go build -o passport-cli ./cli
    ```
    
5. (Optional) Move the binary to a location in your PATH:
    ```bash
    sudo mv passport /usr/local/bin/
   ```

## Usage

### GUI Mode

1. Run `passport.exe`
2. On first launch, set up your master password
3. Authenticate with your master password
4. Use the graphical interface to:
   - Add new passwords/secrets
   - View stored credentials
   - Search for passwords
   - Manage your password vault

### CLI Mode

1. Run `passport.exe --cli` or `passport-cli.exe`
2. Authenticate with your master password
3. Navigate the menu to:
   - Add new passwords
   - Check existing passwords
   - Search for specific credentials
   - Manage your vault

### Command-Line Options

```
PassPort [FLAGS]

FLAGS:
  --cli, -c          Run in command-line interface mode
  --version, -v      Show version information
  --help, -h         Show help message
```

## Security

PassPort takes security seriously. The application features:

- **PBKDF2 Key Derivation**: Strengthens master password against brute-force attacks
- **AES Encryption**: Industry-standard encryption for stored data
- **No Cloud Storage**: All data remains local on your machine
- **Master Password Required**: All access requires authentication



## File Structure

```
PassPort/
├── src/                 # GUI application source code
│   ├── main.go
│   ├── gui.go
│   ├── encrypt.go
│   ├── functions.go
│   └── ...
├── cli/                 # CLI application source code
│   ├── cli.go
│   ├── encrypt.go
│   ├── functions.go
│   └── ...
├── internal/theme/      # Shared theme + config package (no Fyne)
│   ├── config.go
│   ├── defaults.go
│   └── ...
├── go.mod              # Go module definition
└── config.json         # Configuration file
```

## Configuration

PassPort reads `config.json` from (in order): the executable's directory, the working directory, then the platform config directory. On first run a full template with 8 built-in themes is written automatically; older `{"theme": "..."}` configs are migrated in place.

### Theme

Choose the active theme and customize any color. Colors are keyed by Fyne's theme color names (plus the custom `cardBackground` key). Any key you omit falls back to Fyne's default, so themes can be as small or as complete as you like.

```json
{
  "theme": "CustomTheme",
  "themes": {
    "CustomTheme": {
      "background": "#011627",
      "foreground": "#E6F1FF",
      "primary": "#00A6FB",
      "cardBackground": "#0D2137",
      "success": "#3DDC97",
      "error": "#FF5C5C",
      "warning": "#FFC857"
    }
  },
  "cli": {
    "accent": "#00BCD4",
    "error": "#F44336",
    "success": "#4CAF50",
    "warning": "#FFC107"
  }
}
```

Bundled themes: `CustomTheme`, `DarkTheme`, `LightTheme`, `NordTheme`, `DraculaTheme`, `GruvboxDark`, `SolarizedLight`, `MonokaiTheme`.

**Making your own theme:** copy any bundled theme from `config.json`, give it a new name under `themes`, tweak the hex colors, then set `"theme"` to that name. Restart the app to apply. In the GUI you can also switch themes live from **Settings → Appearance**.

Common keys: `background`, `foreground`, `primary`, `button`, `inputBackground`, `inputBorder`, `hover`, `pressed`, `selection`, `separator`, `shadow`, `success`, `error`, `warning`, `cardBackground`.

The `cli` section controls the terminal colors used by the CLI. Colors degrade to the nearest 16-color ANSI value on terminals without truecolor, and are disabled entirely when `NO_COLOR` is set.

### Data Storage

- Master password: `master.key` (stored in the platform config directory)
- Encrypted vault: `SECRET` file (stored in the platform config directory)

## Development

### Prerequisites

- Go 1.26.0+
- For GUI: Fyne framework (included in dependencies)
- OpenGL development libraries

### Dependencies

Key dependencies:
- `fyne.io/fyne/v2` - GUI framework
- `golang.org/x/crypto` - Cryptographic functions
- `golang.org/x/term` - Terminal control

### Building for Different Platforms

GUI application:
```bash
go build -o passport ./src
```

CLI application:
```bash
go build -o passport-cli ./cli
```

## Contributing

Contributions are welcome! Please ensure:
- Code passes security review
- Documentation is updated
- Cross-platform compatibility is maintained


## Support

For issues, questions, or suggestions, please open a Github issue.

## Disclaimer

PassPort is provided as-is. While security has been prioritized, users should regularly review security documentation and updates. Keep your master password safe and unique. I suggest to check my other project [JSrandom](https://github.com/Buct0r/JSrandom), to generate a secure master password.

---

**Version**: 1.0.1
**Last Updated**: December 2026  
**Maintainer**: Buct0r
