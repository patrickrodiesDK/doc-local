#!/bin/bash

# Function to install docsify

source "${SCRIPT_DIR}/modules/docsify-install.sh"

# Constants and variables
PID_FILE="/tmp/docsify.pid"
## Change the path to your log file
LOG_FILE="$HOME/OneDrive - Novo Nordisk/repo/logs/docsify.log"
DEFAULT_PORT=3000
DEFAULT_DOCS_DIR="docs"
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Function to install docsify
# Source modules NEED THE SAME FOR THE REST

source "${SCRIPT_DIR}/modules/docsify-install.sh"

# Function to show banner
show_banner() {
    echo -e "\033[36m"
    cat << "EOF"
#   ________  ________  _________  ________  ________  ________  ________  _______      
#  |\   ___ \|\   __  \|\___   ___\\   __  \|\   ____\|\   __  \|\   __  \|\  ___ \     
#  \ \  \_|\ \ \  \|\  \|___ \  \_\ \  \|\  \ \  \___|\ \  \|\  \ \  \|\  \ \   __/|    
#   \ \  \ \\ \ \   __  \   \ \  \ \ \   __  \ \  \    \ \  \\\  \ \   _  _\ \  \_|/__  
#    \ \  \_\\ \ \  \ \  \   \ \  \ \ \  \ \  \ \  \____\ \  \\\  \ \  \\  \\ \  \_|\ \ 
#     \ \_______\ \__\ \__\   \ \__\ \ \__\ \__\ \_______\ \_______\ \__\\ _\\ \_______\
#      \|_______|\|__|\|__|    \|__|  \|__|\|__|\|_______|\|_______|\|__|\|__|\|_______|
#                                                                                       
#                                                                                       
#                                                                                       
#   ________  ________  ________  ________  ___  ________ ___    ___                    
#  |\   ___ \|\   __  \|\   ____\|\   ____\|\  \|\  _____\\  \  /  /|                   
#  \ \  \_|\ \ \  \|\  \ \  \___|\ \  \___|\ \  \ \  \__/\ \  \/  / /                   
#   \ \  \ \\ \ \  \\\  \ \  \    \ \_____  \ \  \ \   __\\ \    / /                    
#    \ \  \_\\ \ \  \\\  \ \  \____\|____|\  \ \  \ \  \_| \/  /  /                     
#     \ \_______\ \_______\ \_______\____\_\  \ \__\ \__\__/  / /                       
#      \|_______|\|_______|\|_______|\_________\|__|\|__|\___/ /                        
#                                   \|_________|        \|___|/                         
#                                                                                       
#                                                                                       
EOF

    echo -e "\033[0m"
    echo -e "\033[33m📚 Documentation Generator & Server\033[0m"
    echo -e "\033[32mPowered by DataCore Engineering\033[0m"
    echo "----------------------------------------"
}
# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}
#find root directory
get_git_root() {
    # If we're in a submodule, this will get the submodule's root
    local submodule_root=$(git rev-parse --show-superproject-working-tree 2>/dev/null)

    # Try to get the git root of the current repository
    local git_root=$(git rev-parse --show-toplevel 2>/dev/null)

    if [ -n "$submodule_root" ]; then
        # We're in a git repository with submodule
        echo "$submodule_root"
    else
        # Git repo with no submodule
        echo "$git_root"
    fi
}
# Function to start docsify
start_docsify() {
    show_banner
    
    # Find git root directory
    GIT_ROOT=$(get_git_root)
    if [ $? -ne 0 ]; then
        echo "❌ Error: Not a git repository"
        return 1
    fi

    # Check if already running
    if [ -f "$PID_FILE" ]; then
        pid=$(cat "$PID_FILE")
        if ps -p "$pid" > /dev/null; then
            echo "❌ Docsify is already running with PID $pid"
            return 1
        else
            rm "$PID_FILE"
        fi
    fi

    # Check if docs directory exists in git root
    if [ ! -d "$GIT_ROOT/$DEFAULT_DOCS_DIR" ]; then
        echo "❌ Documentation directory '$DEFAULT_DOCS_DIR' not found in repository root."
        echo "Would you like to install Docsify? (y/n)"
        read -r response
        if [[ "$response" =~ ^[Yy]$ ]]; then
            install_docsify
        else
            return 1
        fi
    fi

    echo "🚀 Starting Docsify server..."
    cd "$GIT_ROOT"  # Change to git root directory
    nohup docsify serve $DEFAULT_DOCS_DIR --port $DEFAULT_PORT > >(tee "$LOG_FILE") 2>&1 </dev/null >/dev/null 2>&1 & disown
    echo $! > "$PID_FILE"
    echo "✅ Docsify started on http://localhost:$DEFAULT_PORT (PID: $(cat $PID_FILE))"
    echo "📝 Logs available at $LOG_FILE"
}

# Function to stop docsify
stop_docsify() {
    show_banner
    if [ -f "$PID_FILE" ]; then
        pid=$(cat "$PID_FILE")
        if ps -p "$pid" > /dev/null; then
            echo "🛑 Stopping Docsify (PID: $pid)..."
            kill "$pid"
            rm "$PID_FILE"
            echo "✅ Docsify stopped"
        else
            echo "❌ Docsify process not found"
            rm "$PID_FILE"
        fi
    else
        echo "❌ Docsify is not running"
    fi
}

# Function to show status
show_status() {
    show_banner
    if [ -f "$PID_FILE" ]; then
        pid=$(cat "$PID_FILE")
        if ps -p "$pid" > /dev/null; then
            echo "✅ Docsify is running (PID: $pid)"
            echo "📝 Server URL: http://localhost:$DEFAULT_PORT"
        else
            echo "❌ Docsify is not running"
            rm "$PID_FILE"
        fi
    else
        echo "❌ Docsify is not running"
    fi
}

# Function to show help
show_help() {
    show_banner
    echo "Usage: $0 {install|start|stop|restart|status|help}"
    echo
    echo "Commands:"
    echo "  install  - Install Docsify and create initial documentation"
    echo "  start    - Start Docsify server in background"
    echo "  stop     - Stop Docsify server"
    echo "  restart  - Restart Docsify server"
    echo "  status   - Check if Docsify is running"
    echo "  help     - Show this help message"
    echo
    echo "The server will run on http://localhost:$DEFAULT_PORT"
    echo "Logs are stored in $LOG_FILE"
}

# Main script logic
case "$1" in
    install)
        install_docsify "$DEFAULT_DOCS_DIR"
        ;;
    start)
        start_docsify
        ;;
    stop)
        stop_docsify
        ;;
    restart)
        stop_docsify
        sleep 2
        start_docsify
        ;;
    status)
        show_status
        ;;
    help)
        show_help
        ;;
    *)
        show_help
        exit 1
        ;;
esac

exit 0