#!/bin/bash
#
# MT5 MQL Compiler Installation Script
# Installs dependencies and sets up the environment
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 MT5 MQL Compiler Installation${NC}"
echo "=================================="
echo

# Check if we're on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo -e "${YELLOW}⚠️  This installer is designed for macOS${NC}"
    echo "For other systems, please install Wine manually and run the setup wizard"
    exit 1
fi

# Check if Homebrew is installed
if ! command -v brew &> /dev/null; then
    echo -e "${RED}❌ Homebrew is required but not installed${NC}"
    echo "Please install Homebrew first: https://brew.sh"
    echo
    echo "Quick install:"
    echo '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    exit 1
fi

echo -e "${GREEN}✅ Homebrew found${NC}"

# Install Wine if not present
if ! command -v wine &> /dev/null; then
    echo -e "${YELLOW}📦 Installing Wine...${NC}"
    brew install wine
    echo -e "${GREEN}✅ Wine installed${NC}"
else
    echo -e "${GREEN}✅ Wine already installed${NC}"
fi

# Check Python 3
if ! command -v python3 &> /dev/null; then
    echo -e "${YELLOW}📦 Installing Python 3...${NC}"
    brew install python3
    echo -e "${GREEN}✅ Python 3 installed${NC}"
else
    echo -e "${GREEN}✅ Python 3 already installed${NC}"
fi

# Make scripts executable
echo -e "${BLUE}🔧 Setting up scripts...${NC}"
chmod +x mql-compile compile.py

# Create logs directory
mkdir -p logs

echo -e "${GREEN}✅ Scripts configured${NC}"

# Test Wine installation
echo -e "${BLUE}🧪 Testing Wine installation...${NC}"
if wine --version > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Wine is working${NC}"
else
    echo -e "${YELLOW}⚠️  Wine needs first-time setup${NC}"
    echo "Running Wine configuration..."
    winecfg &
    echo "Please configure Wine and close the window when done"
    wait
fi

# Offer to run setup wizard
echo
echo -e "${BLUE}🧙 Setup Complete!${NC}"
echo
echo "Next steps:"
echo "1. Install MT5 in Wine (if not already installed)"
echo "2. Run the setup wizard: ./mql-compile --setup"
echo "3. Validate your environment: ./mql-compile --validate"
echo "4. Try compiling a sample: ./mql-compile samples/SimpleEA.mq5"
echo

read -p "Would you like to run the setup wizard now? [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    ./mql-compile --setup
fi

echo
echo -e "${GREEN}🎉 Installation complete!${NC}"
echo "Happy coding! 📈"
