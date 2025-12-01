#!/bin/bash

# Function to install docsify
install_docsify() {
    show_banner
    echo "🚀 Starting Docsify installation..."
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

    # Then in your install_docsify function, replace the GIT_ROOT determination with:
    GIT_ROOT=$(get_git_root)
    if [ -z "$GIT_ROOT" ]; then
        echo "❌ Error: Could not determine root directory"
        return 1
    fi
    if [ $? -ne 0 ]; then
        echo "❌ Error: Not a git repository"
        return 1
    fi

    echo "📂 Moving to repository root: $GIT_ROOT"
    cd "$GIT_ROOT"

    # Check if docs directory exists
    if [ -d "$DEFAULT_DOCS_DIR" ]; then
        echo "📁 Directory '$DEFAULT_DOCS_DIR' already exists."
        read -p "Do you want to remove and recreate it? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            echo "🗑️  Removing existing docs directory..."
            rm -rf "$DEFAULT_DOCS_DIR"
        else
            echo "❌ Installation cancelled"
            return 1
        fi
    fi
    #Get repo name
    get_github_repo() {
        local remote_url=$(git config --get remote.origin.url)
        
        if [[ $remote_url =~ ^https://github.com/ ]]; then
            echo $remote_url | sed 's/https:\/\/github.com\///' | sed 's/\.git$//'
        elif [[ $remote_url =~ ^git@github.com: ]]; then
            echo $remote_url | sed 's/git@github.com://' | sed 's/\.git$//'
        else
            echo ""
        fi
    }

    # Check and install dependencies
    if ! command_exists brew; then
        echo "📦 Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi

    if ! command_exists node; then
        echo "📦 Installing Node.js..."
        brew install node
    fi

    # Install Docsify CLI
    echo "📦 Installing Docsify CLI..."
    npm install -g docsify-cli

    # Initialize Docsify first (this creates the directory)
    echo "🛠 Initializing Docsify..."
    docsify init ./$DEFAULT_DOCS_DIR

    # Find and copy markdown files
    echo "🔍 Searching for markdown files from repository root..."
    find . -name "*.md" -not -path "*/$DEFAULT_DOCS_DIR/*" -not -path "*/node_modules/*" -not -path "*/.git/*" | sort | while read -r file; do
      # Get directory path and file name
      dir=$(dirname "$file")
      dir_name=$(echo $dir | sed 's/\.\///g' | sed 's/\//-/g')
      file_name=$(basename "$file")
      
      echo "📄 Processing: $file"
      if [ "$dir" = "." ]; then
          if [ "$file_name" = "README.md" ]; then
              echo "  └── Copying root README to index.md"
              cp "$file" "$DEFAULT_DOCS_DIR/index.md"
          else
              echo "  └── Copying to $DEFAULT_DOCS_DIR/$file_name"
              cp "$file" "$DEFAULT_DOCS_DIR/$file_name"
          fi
      else
        echo "  └── Copying to $DEFAULT_DOCS_DIR/$dir_name/$file_name"
        mkdir -p "$DEFAULT_DOCS_DIR/$dir_name"
        cp "$file" "$DEFAULT_DOCS_DIR/$dir_name/$file_name"
      fi
    done

    # Copy and process images
    echo "📸 Copying images to docs directory..."
    mkdir -p "$DEFAULT_DOCS_DIR/assets/images"

    # Copy and process images
    echo "📸 Copying images to docs directory..."
    mkdir -p "$DEFAULT_DOCS_DIR/assets/images"

    # Copy images and update references
    find . -type f \( -name "*.png" -o -name "*.jpg" -o -name "*.jpeg" -o -name "*.gif" -o -name "*.svg" \) \
        -not -path "*/$DEFAULT_DOCS_DIR/*" \
        -not -path "*/node_modules/*" \
        -not -path "*/.git/*" | while read img; do
        echo "  └── Processing: $img"
        # Copy image to assets
        cp "$img" "$DEFAULT_DOCS_DIR/assets/images/"
        
        # Get filename
        filename=$(basename "$img")
        
        # Update references in markdown files
        find "$DEFAULT_DOCS_DIR" -type f -name "*.md" -exec sed -i '' \
            -e "s|https://github.com/[^)]*/${filename}|assets/images/${filename}|g" \
            -e "s|\.\./${filename}|assets/images/${filename}|g" \
            -e "s|\./${filename}|assets/images/${filename}|g" \
            -e "s|\.\./\.\./${filename}|assets/images/${filename}|g" \
            -e "s|\.\./\.\./\.\./${filename}|assets/images/${filename}|g" \
            -e "s|src=\"${filename}\"|src=\"assets/images/${filename}\"|g" \
            -e "s|src=\"\./${filename}\"|src=\"assets/images/${filename}\"|g" \
            -e "s|src=\"\.\./${filename}\"|src=\"assets/images/${filename}\"|g" \
            -e "s|src=\"\.\./\.\./${filename}\"|src=\"assets/images/${filename}\"|g" \
            -e 's|(\[!\[.*\])(.*\.svg)\](.*)(LICENSE)|$1$2](#/LICENSE)|g' \
            -e 's|(\[!\[.*\])(.*\.svg)\](.*)(STATUS)|$1$2](#/STATUS)|g' \
            -e 's|(\[!\[.*\])(.*\.svg)\](.*)(docs)|$1$2](#/)|g' \
            -e 's|](https://img.shields.io/|](https://img.shields.io/|g' {} \;
    done

    echo "✨ Images processed and references updated"

    # Generate sidebar
    echo "📝 Generating nested sidebar..."
    generate_nested_sidebar "$DEFAULT_DOCS_DIR"
    echo "✨ Nested sidebar generated"


    # Update index.html with custom configuration
    cat > "$DEFAULT_DOCS_DIR/index.html" << 'EOF'
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <title>Documentation</title>
        <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1" />
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <!-- Custom theme styles -->
        <style>
          :root {
            /* Common */
            --base-font-size: 16px;
            --base-line-height: 1.7;
            --heading-h1-font-weight: 700;
            --heading-h2-font-weight: 600;
            --content-max-width: 68em;

            /* Sidebar customization */
            --sidebar-background: var(--dark-background);
            --sidebar-nav-link-color: rgba(255, 255, 255, 0.85);
            --sidebar-nav-link-color--active: #42b983;
            --sidebar-nav-link-color--hover: #42b983;
            --sidebar-nav-link-font-weight: 500;
            --sidebar-nav-link-border-color--active: #42b983;
            --sidebar-nav-link-padding: 0.25em 0;
            --sidebar-nav-link-text-decoration: none;
            --sidebar-nav-link-text-decoration--active: none;
            --sidebar-nav-link-text-decoration--hover: none;
            --sidebar-nav-indent: 1em;
          }
          /* Additional sidebar styling */
          .sidebar {
            border-right: 1px solid var(--sidebar-border-color);
          }
          .sidebar-nav > ul > li > a {
            font-weight: 600;
          }
          .sidebar-nav a:hover {
            text-decoration: none;
            color: var(--sidebar-nav-link-color--hover);
          }
          .sidebar-nav a.active {
            border-right: 2px solid var(--sidebar-nav-link-border-color--active);
          }
          /* GitHub Button */
          .github-corner {
              position: fixed;
              top: 0;
              right: 0;
              z-index: 1000;
          }
          .edit-on-github {
              text-decoration: none;
              font-weight: bold;
              font-size: 14px;
              padding: 6px 12px;
              border-radius: 4px;
              background-color: #42b983;
              color: white;
          }
        </style>
        <style>
            .sidebar-toggle {
                background-color: transparent;
            }
        </style>
        <style>
          #docsify-darklight-theme {
            position: fixed;
            right: 20px;
            top: 20px;
            width: 25px;
            height: 25px;
            background-repeat: no-repeat;
            background-image: var(--toogleImage);
            background-size: cover;
            cursor: pointer;
            user-select: none;
            transition: background-image .15s ease-in-out .15s;
        }

          #docsify-darklight-theme p {
              display: none;
          }
      </style>
      <link rel="stylesheet" href="//cdn.jsdelivr.net/npm/docsify-darklight-theme@latest/dist/style.min.css" title="docsify-darklight-theme" type="text/css"/>
      </head>
      <body>
        <div id="app"></div>
        <!-- GitHub Edit -->
        <script src="//cdn.jsdelivr.net/npm/docsify-edit-on-github"></script>
        <script>
          window.$docsify = {
            name: 'Documentation DPCR',
            loadSidebar: true,
            alias: {
              '/.*/_sidebar.md': '/_sidebar.md'
            },
            // Add this for collapsed sidebar
            sidebarDisplayLevel: 0, // Set this to 1 to collapse all by default
            subMaxLevel: 3,
            auto2top: true,
            repo: 'REPOSITORY',
            plugins: [
                    EditOnGithubPlugin.create(
                      'https://github.com/REPOSITORY/blob/main/',
                      null,
                      'Edit on GitHub'
                    )
                  ],
            search: {
              maxAge: 86400000,
              paths: 'auto',
              placeholder: 'Search',
              noData: 'No Results!',
              depth: 6
            },
            themeable: {
              readyTransition: true,
              responsiveTables: true
            },
            tasklist: {
              labels: {
                task: 'Task',
                done: 'Done',
              },
              // Make checkboxes clickable
              interactive: true,
              // Save changes to localStorage
              localStorage: true
            }
          }
        </script>
        <!-- Required scripts -->
        <script src="//cdn.jsdelivr.net/npm/docsify@4"></script>
        <script src="//cdn.jsdelivr.net/npm/docsify-themeable@0"></script>
        <script src="//cdn.jsdelivr.net/npm/docsify/lib/plugins/search.min.js"></script>
        <!-- Additional plugins -->
        <script src="//cdn.jsdelivr.net/npm/docsify-copy-code/dist/docsify-copy-code.min.js"></script>
        <script src="//cdn.jsdelivr.net/npm/docsify/lib/plugins/zoom-image.min.js"></script>
        <script src="//cdn.jsdelivr.net/npm/prismjs@1/components/prism-bash.min.js"></script>
        <script src="//cdn.jsdelivr.net/npm/prismjs@1/components/prism-yaml.min.js"></script>
        <!-- PDF Generation libraries -->
        <script src="//cdnjs.cloudflare.com/ajax/libs/html2pdf.js/0.10.1/html2pdf.bundle.min.js"></script>
        <script>
          window.generatePDF = () => {
              const element = document.querySelector('.markdown-section');
              const opt = {
                  margin: [10, 10, 10, 10],
                  filename: 'documentation.pdf',
                  html2canvas: { scale: 2 },
                  jsPDF: { unit: 'mm', format: 'a4', orientation: 'portrait' }
              };
              
              html2pdf().set(opt).from(element).save();
              }
        </script>
        <!-- Add the collapse plugin -->
        <script src="//cdn.jsdelivr.net/npm/docsify-sidebar-collapse/dist/docsify-sidebar-collapse.min.js"></script>
        <link rel="stylesheet" href="//cdn.jsdelivr.net/npm/docsify-sidebar-collapse/dist/sidebar.min.css" />
        <script src="//cdn.jsdelivr.net/npm/docsify-darklight-theme@latest/dist/index.min.js"></script>
      </body>
    </html>
EOF
    # Replacing REPOSITORY by correct value:
    GITHUB_REPO=$(get_github_repo)
    if [ -n "$GITHUB_REPO" ]; then
        echo "GitHub repository: $GITHUB_REPO"
        # Fix for macOS sed
        if [[ "$OSTYPE" == "darwin"* ]]; then
            # macOS version
            sed -i '' "s|REPOSITORY|$GITHUB_REPO|g" "$DEFAULT_DOCS_DIR/index.html"
        else
            # Linux version
            sed -i "s|REPOSITORY|$GITHUB_REPO|g" "$DEFAULT_DOCS_DIR/index.html"
        fi
    else
        echo "❌ Error: Could not determine GitHub repository"
    fi
    echo "✨ Docsify installation complete in $GIT_ROOT/$DEFAULT_DOCS_DIR"
    echo "🌐 Run 'serve-docs.sh start' to start the documentation server"
}

# Function to generate nested sidebar
generate_nested_sidebar() {
    local base_path="$1"
    
    # Initialize sidebar
    echo "<!-- docs/_sidebar.md -->" > "$base_path/_sidebar.md"
    echo "* [Home](./)" >> "$base_path/_sidebar.md"

    # Create temporary file to store structure
    temp_file=$(mktemp)

    # First pass: collect all paths and their depths
    find . -type f -name "*.md" -not -path "*/$base_path/*" -not -path "*/node_modules/*" -not -path "*/.git/*" | sort | while read -r file; do
        # Get directory path and file name
        dir=$(dirname "$file")
        dir_name=$(echo $dir | sed 's/\.\///g' | sed 's/\//-/g')
        file_name=$(basename "$file")
        file_name_without_ext="${file_name%.*}"

        # Calculate depth
        depth=$(echo "$dir" | tr -cd '/' | wc -c)
        
        # Handle different file locations
        if [ "$dir" = "." ]; then
            if [ "$file_name" = "README.md" ]; then
                continue  # Skip root README as it's already handled by Home
            else
                # Root level markdown files
                echo "0|.|$file_name_without_ext" >> "$temp_file"
            fi
        else
            if [ "$file_name" = "README.md" ]; then
                # README files in subdirectories
                echo "$depth|$dir_name|$dir_name" >> "$temp_file"
            else
                # Other markdown files in subdirectories
                echo "$depth|$dir_name|$file_name_without_ext" >> "$temp_file"
            fi
        fi
    done

    # Second pass: generate nested structure
    prev_depth=0
    while IFS='|' read -r depth path name; do
        if [ "$path" = "." ]; then
            # Root level files
            echo "* [$name]($name)" >> "$base_path/_sidebar.md"
        else
            # Add indentation based on depth
            indent=$(printf '%*s' "$depth" '')
            if [ "$name" = "$(basename "$path")" ]; then
                # It's a README.md, link to directory
                echo "$indent* [$name]($path/)" >> "$base_path/_sidebar.md"
            else
                # It's another markdown file
                echo "$indent* [$name]($path/$name)" >> "$base_path/_sidebar.md"
            fi
        fi
    done < "$temp_file"

    # Cleanup
    rm "$temp_file"
}