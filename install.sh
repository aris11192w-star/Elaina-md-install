cat > install.sh << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "=========================================="
echo "  Install Ubuntu + nvm + Node.js 21"
echo "  + ffmpeg + Elaina-md bot (unzip otomatis)"
echo "=========================================="

# Update Termux host
pkg update -y && pkg upgrade -y

# Install proot-distro jika perlu
if ! command -v proot-distro &> /dev/null; then
    pkg install proot-distro -y
fi

# Install Ubuntu jika belum
if ! proot-distro list | grep -q "ubuntu"; then
    proot-distro install ubuntu
fi

# Install dependencies di Ubuntu (curl, git, ffmpeg, unzip)
proot-distro login ubuntu -- bash -c "
    apt update -y && apt upgrade -y
    apt install -y curl git ffmpeg unzip
"

# Install nvm & Node.js 21
proot-distro login ubuntu -- bash --login -c "
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
    export NVM_DIR=\"\$HOME/.nvm\"
    [ -s \"\$NVM_DIR/nvm.sh\" ] && \. \"\$NVM_DIR/nvm.sh\"
    nvm install 21
    nvm alias default 21
"

# Clone, unzip, install, dan jalankan bot
proot-distro login ubuntu --bind ~/storage:/mnt/storage -- bash --login -c "
    export NVM_DIR=\"\$HOME/.nvm\"
    [ -s \"\$NVM_DIR/nvm.sh\" ] && \. \"\$NVM_DIR/nvm.sh\"

    REPO_URL='https://github.com/aris11192w-star/Elaina-md.git'
    TARGET_DIR=\"\$HOME/Elaina-md\"

    if [ -d \"\$TARGET_DIR\" ]; then
        rm -rf \"\$TARGET_DIR\"
    fi

    git clone \"\$REPO_URL\" \"\$TARGET_DIR\"
    cd \"\$TARGET_DIR\"

    ZIP_FILE=\$(ls *.zip 2>/dev/null | head -n1)
    if [ -n \"\$ZIP_FILE\" ]; then
        unzip -o \"\$ZIP_FILE\"
        EXTRACT_DIR=\"\${ZIP_FILE%.zip}\"
        if [ -d \"\$EXTRACT_DIR\" ]; then
            cd \"\$EXTRACT_DIR\"
        else
            NEW_DIR=\$(find . -maxdepth 1 -type d ! -name '.' ! -name '..' | head -n1 | sed 's|^\./||')
            [ -n \"\$NEW_DIR\" ] && cd \"\$NEW_DIR\"
        fi
    fi

    if [ ! -f 'package.json' ]; then
        echo 'ERROR: package.json tidak ditemukan! Isi direktori:'
        ls -la
        exit 1
    fi

    npm install
    npm start
"
EOF