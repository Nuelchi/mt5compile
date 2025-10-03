# 🚀 MT5 MQL5 Command Line Compiler

A comprehensive Python-based MQL5/MQL4 compilation system for macOS/Linux using Wine. No more heavy MetaEditor GUI - compile your Expert Advisors and indicators from the command line with style!

## ✨ Features

- 🔥 **Fast Command-Line Compilation** - No GUI needed
- 🍷 **Wine Integration** - Works seamlessly with Wine/Wineskin
- 📊 **Intelligent Error Parsing** - Clear, readable error messages
- 🔍 **Syntax Checking** - Quick syntax validation without full compilation
- 📁 **Batch Compilation** - Compile entire directories at once
- 🎯 **Vim/Neovim Integration** - Full editor support with quickfix
- ⚙️ **Interactive Setup** - Easy configuration wizard
- 📋 **Detailed Logging** - Comprehensive compilation logs
- 🎨 **Colorful Output** - Beautiful terminal interface

## 🛠️ Installation

### Prerequisites

1. **Wine** installed and configured
2. **MT5** installed via Wine/Wineskin
3. **Python 3** (usually pre-installed on macOS)

### Quick Setup

```bash
# Clone or download the mt5 folder
cd mt5

# Run the setup wizard
./mql-compile --setup

# Validate your environment
./mql-compile --validate
```

## 🚀 Quick Start

### Compile a Single File
```bash
# Simple compilation
./mql-compile MyEA.mq5

# With verbose output
./mql-compile MyEA.mq5 -v

# Syntax check only
./mql-compile MyEA.mq5 -s
```

### Batch Compilation
```bash
# Compile all MQL files in a directory
./mql-compile -d ./EAs

# Compile with custom output directory
./mql-compile MyEA.mq5 -o ./compiled
```

### Using Python Directly
```bash
python3 compile.py MyEA.mq5 --verbose
python3 compile.py --directory ./EAs
python3 compile.py --setup
```

## 📋 Command Reference

### Basic Commands
| Command | Description |
|---------|-------------|
| `./mql-compile <file.mq5>` | Compile single file |
| `./mql-compile -d <directory>` | Compile all files in directory |
| `./mql-compile -s <file.mq5>` | Syntax check only |
| `./mql-compile --setup` | Run interactive setup wizard |
| `./mql-compile --validate` | Validate Wine/MT5 installation |

### Options
| Option | Description |
|--------|-------------|
| `-v, --verbose` | Verbose output |
| `-o, --output <dir>` | Output directory for compiled files |
| `-s, --syntax` | Syntax check only (no compilation) |
| `-h, --help` | Show help message |

### Make Commands
```bash
make compile FILE=MyEA.mq5     # Compile specific file
make syntax FILE=MyEA.mq5      # Syntax check
make batch DIR=./EAs           # Batch compile
make setup                     # Run setup
make validate                  # Validate environment
make clean                     # Clean log files
make install                   # Install to system PATH
make test                      # Create and compile test file
```

## ⚙️ Configuration

### Config File (`config.json`)
```json
{
  "wine_path": "wine",
  "mt5_app_path": "~/Applications/Wineskin/MT5.app",
  "metaeditor_exe": "drive_c/Program Files/MT5/MetaEditor64.exe",
  "mql5_include_path": "drive_c/Program Files/MT5/MQL5",
  "default_project_path": "~/Projects/EA",
  "log_dir": "./logs",
  "verbose": false,
  "auto_open_log": false,
  "compilation_timeout": 60,
  "editor_command": "code"
}
```

### Environment Setup

#### For Standard MT5 Installation:
```json
{
  "mt5_app_path": "~/Applications/Wineskin/MT5.app",
  "metaeditor_exe": "drive_c/Program Files/MT5/MetaEditor64.exe"
}
```

#### For Custom Installation:
```json
{
  "mt5_app_path": "/path/to/your/MT5.app",
  "metaeditor_exe": "drive_c/Program Files/MetaTrader 5/MetaEditor64.exe"
}
```

## 🎯 Vim/Neovim Integration

### Lua Configuration (Neovim)
Add to your `init.lua`:

```lua
-- Load the MQL compiler plugin
local mql = require('path.to.mt5.mql-nvim')

mql.setup({
    compiler_path = "~/trainNew/mt5/compile.py",
    auto_compile = false,
    show_quickfix = true,
    compile_on_save = false,
})
```

### Key Mappings
- `<leader>mc` - Compile current file
- `<leader>ms` - Syntax check
- `<leader>mv` - Validate environment

### Commands
- `:MQLCompile` - Compile current file
- `:MQLSyntax` - Syntax check
- `:MQLSetup` - Run setup wizard
- `:MQLValidate` - Validate environment

### Vim Integration (Vimscript)
Add to your `.vimrc`:

```vim
" MQL5 compilation
function! CompileMQL()
    let l:file = expand('%:p')
    if l:file =~ '\.mq[45]$'
        execute '!python3 ~/trainNew/mt5/compile.py "' . l:file . '"'
    else
        echo "Not an MQL file"
    endif
endfunction

" Key mapping
nnoremap <leader>mc :call CompileMQL()<CR>

" Auto-compile on save (optional)
autocmd BufWritePost *.mq4,*.mq5 call CompileMQL()
```

## 📁 Project Structure

```
mt5/
├── compile.py              # Main Python compiler
├── mql-compile            # Bash wrapper script
├── config.json            # Configuration file
├── Makefile               # Make integration
├── mql-nvim.lua          # Neovim plugin
├── logs/                  # Compilation logs
├── samples/               # Sample MQL files
│   ├── SimpleEA.mq5
│   └── TestIndicator.mq5
└── README.md             # This file
```

## 🔧 Troubleshooting

### Common Issues

#### 1. Wine Not Found
```bash
# Install Wine via Homebrew
brew install wine

# Or specify custom Wine path
./mql-compile --setup
```

#### 2. MetaEditor Path Issues
```bash
# Find your MetaEditor location
find ~/Applications -name "MetaEditor*.exe" 2>/dev/null

# Update config
./mql-compile --setup
```

#### 3. Compilation Errors
```bash
# Check detailed logs
ls -la logs/
cat logs/latest.log

# Validate environment
./mql-compile --validate
```

#### 4. Permission Denied
```bash
# Make scripts executable
chmod +x mql-compile compile.py
```

### Debug Mode
```bash
# Run with maximum verbosity
./mql-compile MyEA.mq5 -v

# Check specific log file
python3 compile.py MyEA.mq5 --verbose
```

## 🎨 Sample MQL5 Code

### Simple Expert Advisor
```mql5
//+------------------------------------------------------------------+
//|                                                     SimpleEA.mq5 |
//+------------------------------------------------------------------+
#property copyright "Copyright 2024, TrainFlow"
#property version   "1.00"

#include <Trade\\Trade.mqh>

input double LotSize = 0.1;
input int RSI_Period = 14;

CTrade trade;
int rsi_handle;

int OnInit() {
    rsi_handle = iRSI(_Symbol, PERIOD_CURRENT, RSI_Period, PRICE_CLOSE);
    return INIT_SUCCEEDED;
}

void OnTick() {
    double rsi[];
    if(CopyBuffer(rsi_handle, 0, 0, 1, rsi) > 0) {
        if(rsi[0] < 30) {
            trade.Buy(LotSize);
        }
        if(rsi[0] > 70) {
            trade.Sell(LotSize);
        }
    }
}
```

## 🔄 Workflow Examples

### Daily Development Workflow
```bash
# 1. Edit your EA in your favorite editor
code MyAwesomeEA.mq5

# 2. Quick syntax check
./mql-compile -s MyAwesomeEA.mq5

# 3. Full compilation
./mql-compile MyAwesomeEA.mq5

# 4. Check logs if needed
cat logs/MyAwesomeEA_*.log
```

### Batch Processing
```bash
# Compile all EAs in a project
./mql-compile -d ./MyProject/EAs

# Compile with custom output
./mql-compile -d ./src -o ./build

# Clean and rebuild
make clean
make batch DIR=./src
```

### CI/CD Integration
```bash
#!/bin/bash
# Build script for CI

cd mt5
./mql-compile --validate || exit 1

for file in ../EAs/*.mq5; do
    ./mql-compile "$file" -o ../build/ || exit 1
done

echo "✅ All EAs compiled successfully"
```

## 🛡️ Path Handling

The compiler automatically handles path conversion between Unix and Wine formats:

- **Unix Path**: `/Users/username/Projects/EA/MyEA.mq5`
- **Wine Path**: `Z:\\Users\\username\\Projects\\EA\\MyEA.mq5`

### Include Path Resolution
```mql5
// These includes work automatically:
#include <Trade\\Trade.mqh>         // Standard MT5 includes
#include "MyInclude.mqh"            // Local includes
#include "subfolder\\Helper.mqh"    // Subfolder includes
```

## 🎯 Advanced Features

### Interactive Mode
```bash
./mql-compile
# Starts interactive session
> compile MyEA.mq5
> batch ./EAs
> validate
> quit
```

### Custom Error Parsing
The compiler intelligently parses MT5 compilation errors and displays them in a readable format:

```
🚨 Compilation Errors:
--------------------------------------------------
  1. [149] 'variable_name' - unexpected token, probably type is missing?
     📍 MyEA.mq5(45,12)
  
  2. [154] 'bool' - semicolon expected
     📍 MyEA.mq5(47,1)
--------------------------------------------------
```

### Log Management
```bash
# View recent logs
ls -la logs/

# Clean old logs
make clean

# Auto-open logs (set in config)
"auto_open_log": true
```

## 🚀 Performance Tips

1. **Use Syntax Check First**: `./mql-compile -s file.mq5`
2. **Batch Compile**: Process multiple files at once
3. **Enable Verbose Mode**: Get detailed compilation info
4. **Use Make**: Leverage Makefile for complex builds
5. **Editor Integration**: Set up vim/nvim for seamless workflow

## 🔧 System Integration

### Install Globally
```bash
# Install to system PATH
make install

# Now use from anywhere
mql-compile ~/Projects/MyEA.mq5
```

### Shell Aliases
Add to your `.bashrc` or `.zshrc`:

```bash
alias mqlc='~/trainNew/mt5/mql-compile'
alias mqlcompile='~/trainNew/mt5/mql-compile'
alias mqls='~/trainNew/mt5/mql-compile -s'  # Syntax check
```

## 📊 Supported Features

### ✅ Fully Supported
- [x] MQL5 Expert Advisors (.mq5)
- [x] MQL4 Expert Advisors (.mq4)  
- [x] Custom Indicators
- [x] Scripts
- [x] Include files (.mqh)
- [x] Standard MT5 libraries
- [x] Wine path conversion
- [x] Error parsing
- [x] Batch compilation
- [x] Vim/Neovim integration

### 🔄 In Development
- [ ] VSCode extension
- [ ] Windows native support  
- [ ] MT4 indicator compilation
- [ ] Automated testing integration
- [ ] Build system templates

## 🤝 Contributing

Found a bug or want to add a feature? Contributions welcome!

1. Fork the repository
2. Create a feature branch
3. Test your changes
4. Submit a pull request

## 📞 Support

- 🐛 **Issues**: Check logs in `./logs/` directory
- 💡 **Feature Requests**: Open an issue
- 📚 **Documentation**: This README
- 🔧 **Setup Help**: Run `./mql-compile --setup`

## 📜 License

MIT License - feel free to use in your projects!

## 🙏 Acknowledgments

- Based on the excellent research from [MT5_COMPILE.md](./MT5_COMPILE.md)
- Inspired by the MT5 community and Wine project
- Built for the TrainFlow ecosystem

---

**Happy Trading! 📈**

*Made with ❤️ for the MT5 community*
