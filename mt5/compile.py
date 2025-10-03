#!/usr/bin/env python3
"""
MT5 MQL5 Compiler
A Python-based MQL5 compilation system for macOS/Linux using Wine
"""

import os
import sys
import subprocess
import argparse
import json
import time
from pathlib import Path
from typing import Dict, List, Optional, Tuple
import re

class MT5Compiler:
    """MT5 MQL5 Compiler with Wine support"""
    
    def __init__(self, config_file: str = "config.json"):
        self.config_file = config_file
        self.config = self.load_config()
        self.setup_paths()
    
    def load_config(self) -> Dict:
        """Load configuration from JSON file"""
        default_config = {
            "wine_path": "wine",
            "mt5_app_path": "~/Applications/Wineskin/MT5.app",
            "metaeditor_exe": "drive_c/Program Files/MT5/MetaEditor64.exe",
            "mql5_include_path": "drive_c/Program Files/MT5/MQL5",
            "default_project_path": "~/Projects/EA",
            "log_dir": "./logs",
            "verbose": False,
            "auto_open_log": False
        }
        
        if os.path.exists(self.config_file):
            try:
                with open(self.config_file, 'r') as f:
                    user_config = json.load(f)
                default_config.update(user_config)
            except Exception as e:
                print(f"⚠️  Warning: Could not load config file: {e}")
                print("Using default configuration...")
        
        return default_config
    
    def save_config(self):
        """Save current configuration to file"""
        with open(self.config_file, 'w') as f:
            json.dump(self.config, f, indent=2)
    
    def setup_paths(self):
        """Setup and validate paths"""
        # Expand user paths
        self.mt5_app_path = Path(self.config["mt5_app_path"]).expanduser()
        self.metaeditor_path = self.mt5_app_path / self.config["metaeditor_exe"]
        self.mql5_include_path = self.mt5_app_path / self.config["mql5_include_path"]
        self.project_path = Path(self.config["default_project_path"]).expanduser()
        self.log_dir = Path(self.config["log_dir"])
        
        # Create log directory
        self.log_dir.mkdir(exist_ok=True)
    
    def validate_environment(self) -> bool:
        """Validate Wine and MT5 installation"""
        print("🔍 Validating environment...")
        
        # Check Wine
        try:
            result = subprocess.run([self.config["wine_path"], "--version"], 
                                  capture_output=True, text=True)
            if result.returncode == 0:
                print(f"✅ Wine found: {result.stdout.strip()}")
            else:
                print("❌ Wine not found or not working")
                return False
        except FileNotFoundError:
            print("❌ Wine not found in PATH")
            return False
        
        # Check MT5 installation
        if not self.metaeditor_path.exists():
            print(f"❌ MetaEditor not found at: {self.metaeditor_path}")
            print("💡 Update the mt5_app_path and metaeditor_exe in config.json")
            return False
        
        print(f"✅ MetaEditor found: {self.metaeditor_path}")
        
        # Check MQL5 include path
        if not self.mql5_include_path.exists():
            print(f"⚠️  MQL5 include path not found: {self.mql5_include_path}")
            print("💡 Compilation may fail for files with #include statements")
        else:
            print(f"✅ MQL5 includes found: {self.mql5_include_path}")
        
        return True
    
    def convert_to_wine_path(self, unix_path: str) -> str:
        """Convert Unix path to Wine Z: path"""
        abs_path = Path(unix_path).resolve()
        wine_path = f"Z:{abs_path}".replace("/", "\\")
        return wine_path
    
    def compile_file(self, mql_file: str, output_dir: Optional[str] = None, 
                    syntax_only: bool = False) -> Tuple[bool, str, str]:
        """Compile a single MQL5 file"""
        mql_path = Path(mql_file).resolve()
        
        if not mql_path.exists():
            return False, f"File not found: {mql_path}", ""
        
        if not mql_path.suffix.lower() in ['.mq5', '.mq4']:
            return False, f"Not an MQL file: {mql_path}", ""
        
        print(f"🔨 Compiling: {mql_path.name}")
        
        # Setup paths
        wine_source_path = self.convert_to_wine_path(str(mql_path))
        
        # Log file
        log_file = self.log_dir / f"{mql_path.stem}_{int(time.time())}.log"
        wine_log_path = self.convert_to_wine_path(str(log_file))
        
        # Build command
        cmd = [
            self.config["wine_path"],
            str(self.metaeditor_path),
            f'/compile:"{wine_source_path}"',
            f'/log:"{wine_log_path}"'
        ]
        
        if syntax_only:
            cmd.append('/s')
        
        if self.config["verbose"]:
            print(f"🔧 Command: {' '.join(cmd)}")
        
        # Execute compilation
        try:
            start_time = time.time()
            result = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
            compile_time = time.time() - start_time
            
            # Read log file
            log_content = ""
            if log_file.exists():
                with open(log_file, 'r', encoding='utf-8', errors='ignore') as f:
                    log_content = f.read()
            
            # Parse results
            success = self.parse_compilation_log(log_content)
            
            if success:
                print(f"✅ Compilation successful ({compile_time:.2f}s)")
                if output_dir:
                    self.copy_output_file(mql_path, output_dir)
            else:
                print(f"❌ Compilation failed ({compile_time:.2f}s)")
            
            if self.config["auto_open_log"] and log_file.exists():
                subprocess.run(["open", str(log_file)], check=False)
            
            return success, log_content, str(log_file)
            
        except subprocess.TimeoutExpired:
            return False, "Compilation timeout", ""
        except Exception as e:
            return False, f"Compilation error: {e}", ""
    
    def parse_compilation_log(self, log_content: str) -> bool:
        """Parse compilation log and extract results"""
        if not log_content:
            return False
        
        # Look for result line
        result_pattern = r"Result:\s*(\d+)\s*errors?,\s*(\d+)\s*warnings?"
        match = re.search(result_pattern, log_content, re.IGNORECASE)
        
        if match:
            errors = int(match.group(1))
            warnings = int(match.group(2))
            
            if errors == 0:
                print(f"📊 Result: {errors} errors, {warnings} warnings")
                return True
            else:
                print(f"📊 Result: {errors} errors, {warnings} warnings")
                self.display_errors(log_content)
                return False
        
        # Fallback: check for "code generated"
        if "code generated" in log_content.lower():
            print("📊 Result: Compilation appears successful")
            return True
        
        print("📊 Result: Could not determine compilation status")
        return False
    
    def display_errors(self, log_content: str):
        """Display compilation errors in a readable format"""
        print("\n🚨 Compilation Errors:")
        print("-" * 50)
        
        # Extract error lines
        error_patterns = [
            r"(.+?)\s*:\s*error\s*(\d+):\s*(.+)",
            r"(.+?)\s*:\s*Error\s*(\d+):\s*(.+)",
            r"(.+?)\((\d+),(\d+)\)\s*:\s*error\s*(\d+):\s*(.+)"
        ]
        
        lines = log_content.split('\n')
        error_count = 0
        
        for line in lines:
            for pattern in error_patterns:
                match = re.search(pattern, line, re.IGNORECASE)
                if match:
                    error_count += 1
                    if len(match.groups()) >= 3:
                        file_info = match.group(1)
                        error_code = match.group(2) if len(match.groups()) >= 2 else "?"
                        error_msg = match.group(-1)  # Last group is usually the message
                        print(f"  {error_count}. [{error_code}] {error_msg}")
                        print(f"     📍 {file_info}")
                    break
        
        if error_count == 0:
            print("  (No detailed error information found)")
        
        print("-" * 50)
    
    def copy_output_file(self, source_file: Path, output_dir: str):
        """Copy compiled .ex5/.ex4 file to output directory"""
        output_path = Path(output_dir)
        output_path.mkdir(parents=True, exist_ok=True)
        
        # Find compiled file
        if source_file.suffix.lower() == '.mq5':
            compiled_file = source_file.with_suffix('.ex5')
        else:
            compiled_file = source_file.with_suffix('.ex4')
        
        if compiled_file.exists():
            destination = output_path / compiled_file.name
            subprocess.run(["cp", str(compiled_file), str(destination)], check=False)
            print(f"📁 Output copied to: {destination}")
    
    def batch_compile(self, directory: str, pattern: str = "*.mq5") -> Dict[str, bool]:
        """Compile multiple files in a directory"""
        dir_path = Path(directory)
        if not dir_path.exists():
            print(f"❌ Directory not found: {directory}")
            return {}
        
        files = list(dir_path.glob(pattern))
        if not files:
            print(f"❌ No files matching '{pattern}' found in {directory}")
            return {}
        
        print(f"🔨 Batch compiling {len(files)} files...")
        results = {}
        
        for file_path in files:
            success, log_content, log_file = self.compile_file(str(file_path))
            results[str(file_path)] = success
            
            if not success:
                print(f"❌ Failed: {file_path.name}")
            
            # Brief pause between compilations
            time.sleep(0.5)
        
        # Summary
        successful = sum(1 for result in results.values() if result)
        total = len(results)
        print(f"\n📊 Batch compilation complete: {successful}/{total} successful")
        
        return results
    
    def setup_wizard(self):
        """Interactive setup wizard"""
        print("🧙 MT5 Compiler Setup Wizard")
        print("=" * 40)
        
        # Wine path
        wine_path = input(f"Wine path [{self.config['wine_path']}]: ").strip()
        if wine_path:
            self.config['wine_path'] = wine_path
        
        # MT5 app path
        mt5_path = input(f"MT5 app path [{self.config['mt5_app_path']}]: ").strip()
        if mt5_path:
            self.config['mt5_app_path'] = mt5_path
        
        # Project path
        project_path = input(f"Default project path [{self.config['default_project_path']}]: ").strip()
        if project_path:
            self.config['default_project_path'] = project_path
        
        # Auto-open logs
        auto_open = input("Auto-open logs after compilation? [y/N]: ").strip().lower()
        self.config['auto_open_log'] = auto_open in ['y', 'yes']
        
        # Verbose mode
        verbose = input("Enable verbose mode? [y/N]: ").strip().lower()
        self.config['verbose'] = verbose in ['y', 'yes']
        
        # Save config
        self.save_config()
        self.setup_paths()
        
        print("✅ Configuration saved!")
        
        # Validate
        if self.validate_environment():
            print("✅ Setup complete! Ready to compile.")
        else:
            print("⚠️  Setup complete, but environment validation failed.")


def main():
    parser = argparse.ArgumentParser(description="MT5 MQL5 Compiler")
    parser.add_argument("file", nargs="?", help="MQL5 file to compile")
    parser.add_argument("-d", "--directory", help="Compile all files in directory")
    parser.add_argument("-o", "--output", help="Output directory for compiled files")
    parser.add_argument("-s", "--syntax", action="store_true", help="Syntax check only")
    parser.add_argument("-v", "--verbose", action="store_true", help="Verbose output")
    parser.add_argument("--setup", action="store_true", help="Run setup wizard")
    parser.add_argument("--validate", action="store_true", help="Validate environment")
    parser.add_argument("--config", default="config.json", help="Config file path")
    
    args = parser.parse_args()
    
    # Initialize compiler
    compiler = MT5Compiler(args.config)
    
    if args.verbose:
        compiler.config["verbose"] = True
    
    # Handle commands
    if args.setup:
        compiler.setup_wizard()
        return
    
    if args.validate:
        if compiler.validate_environment():
            print("✅ Environment validation successful!")
        else:
            print("❌ Environment validation failed!")
            sys.exit(1)
        return
    
    if args.directory:
        results = compiler.batch_compile(args.directory)
        failed_files = [f for f, success in results.items() if not success]
        if failed_files:
            print(f"\n❌ Failed files:")
            for file in failed_files:
                print(f"  - {file}")
            sys.exit(1)
        return
    
    if args.file:
        success, log_content, log_file = compiler.compile_file(
            args.file, args.output, args.syntax
        )
        if not success:
            print(f"\n📋 Log file: {log_file}")
            sys.exit(1)
        return
    
    # Interactive mode
    print("🚀 MT5 MQL5 Compiler")
    print("Type 'help' for commands or drag & drop an MQL file")
    
    while True:
        try:
            user_input = input("\n> ").strip()
            
            if user_input.lower() in ['quit', 'exit', 'q']:
                break
            elif user_input.lower() == 'help':
                print("""
Available commands:
  compile <file>     - Compile MQL file
  batch <directory>  - Compile all MQL files in directory
  validate          - Validate environment
  setup             - Run setup wizard
  help              - Show this help
  quit/exit/q       - Exit
""")
            elif user_input.lower() == 'validate':
                compiler.validate_environment()
            elif user_input.lower() == 'setup':
                compiler.setup_wizard()
            elif user_input.startswith('compile '):
                file_path = user_input[8:].strip()
                compiler.compile_file(file_path)
            elif user_input.startswith('batch '):
                dir_path = user_input[6:].strip()
                compiler.batch_compile(dir_path)
            elif user_input and Path(user_input).exists():
                # Direct file path
                compiler.compile_file(user_input)
            else:
                print("Unknown command. Type 'help' for available commands.")
        
        except KeyboardInterrupt:
            print("\n👋 Goodbye!")
            break
        except Exception as e:
            print(f"❌ Error: {e}")


if __name__ == "__main__":
    main()
