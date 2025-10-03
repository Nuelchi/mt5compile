# Makefile for MQL5 compilation
# Usage: make compile FILE=MyEA.mq5

PYTHON = python3
COMPILER = ./compile.py
MQL_FILE ?= $(FILE)

# Default target
.PHONY: help
help:
	@echo "🚀 MT5 MQL Compiler Makefile"
	@echo ""
	@echo "Usage:"
	@echo "  make compile FILE=MyEA.mq5     # Compile specific file"
	@echo "  make syntax FILE=MyEA.mq5      # Syntax check only"
	@echo "  make batch DIR=./EAs           # Compile directory"
	@echo "  make setup                     # Run setup wizard"
	@echo "  make validate                  # Validate environment"
	@echo "  make clean                     # Clean log files"
	@echo "  make install                   # Install to system PATH"
	@echo ""

# Compile single file
.PHONY: compile
compile:
	@if [ -z "$(MQL_FILE)" ]; then \
		echo "❌ Usage: make compile FILE=MyEA.mq5"; \
		exit 1; \
	fi
	$(PYTHON) $(COMPILER) "$(MQL_FILE)" -v

# Syntax check only
.PHONY: syntax
syntax:
	@if [ -z "$(MQL_FILE)" ]; then \
		echo "❌ Usage: make syntax FILE=MyEA.mq5"; \
		exit 1; \
	fi
	$(PYTHON) $(COMPILER) "$(MQL_FILE)" -s -v

# Batch compile directory
.PHONY: batch
batch:
	@if [ -z "$(DIR)" ]; then \
		echo "❌ Usage: make batch DIR=./EAs"; \
		exit 1; \
	fi
	$(PYTHON) $(COMPILER) -d "$(DIR)" -v

# Setup wizard
.PHONY: setup
setup:
	$(PYTHON) $(COMPILER) --setup

# Validate environment
.PHONY: validate
validate:
	$(PYTHON) $(COMPILER) --validate

# Clean log files
.PHONY: clean
clean:
	@echo "🧹 Cleaning log files..."
	@rm -rf logs/*.log
	@echo "✅ Log files cleaned"

# Install to system PATH
.PHONY: install
install:
	@echo "📦 Installing mql-compile to /usr/local/bin..."
	@chmod +x mql-compile
	@sudo cp mql-compile /usr/local/bin/
	@sudo cp compile.py /usr/local/bin/mql-compile.py
	@sudo cp config.json /usr/local/etc/mql-compile-config.json 2>/dev/null || true
	@echo "✅ Installation complete!"
	@echo "💡 You can now use 'mql-compile' from anywhere"

# Uninstall from system
.PHONY: uninstall
uninstall:
	@echo "🗑️  Uninstalling mql-compile..."
	@sudo rm -f /usr/local/bin/mql-compile
	@sudo rm -f /usr/local/bin/mql-compile.py
	@sudo rm -f /usr/local/etc/mql-compile-config.json
	@echo "✅ Uninstallation complete"

# Test compilation with sample file
.PHONY: test
test:
	@echo "🧪 Creating test MQL5 file..."
	@echo '#property copyright "Test EA"' > test.mq5
	@echo '#property link      "https://trainflow.dev"' >> test.mq5
	@echo '#property version   "1.00"' >> test.mq5
	@echo '' >> test.mq5
	@echo 'int OnInit() {' >> test.mq5
	@echo '    Print("Test EA initialized");' >> test.mq5
	@echo '    return INIT_SUCCEEDED;' >> test.mq5
	@echo '}' >> test.mq5
	@echo '' >> test.mq5
	@echo 'void OnTick() {' >> test.mq5
	@echo '    // Test tick function' >> test.mq5
	@echo '}' >> test.mq5
	@echo "✅ Test file created: test.mq5"
	@echo "🔨 Compiling test file..."
	$(PYTHON) $(COMPILER) test.mq5 -v

# Create sample project structure
.PHONY: init-project
init-project:
	@echo "📁 Creating sample project structure..."
	@mkdir -p sample-project/{EAs,Indicators,Scripts,Include}
	@echo "✅ Project structure created in sample-project/"
