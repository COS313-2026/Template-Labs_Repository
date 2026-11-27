#!/bin/bash
set -e

export DEBIAN_FRONTEND=noninteractive

echo "Updating package lists..."
sudo apt-get update

echo "Installing PostgreSQL client..."
sudo DEBIAN_FRONTEND=noninteractive apt-get install -yq postgresql-client

echo "Installing Python 3, Pip, and development tools..."
sudo DEBIAN_FRONTEND=noninteractive apt-get install -yq python3 python3-pip python3-venv python-is-python3

echo "Configuring pip to permit global user packages..."
mkdir -p ~/.config/pip
cat << 'EOF' > ~/.config/pip/pip.conf
[global]
break-system-packages = true
EOF

echo "Installing Python Data Engineering & Dashboard libraries (psycopg2-binary, pandas, streamlit)..."
pip3 install --break-system-packages --no-cache-dir psycopg2-binary pandas streamlit

echo "Checking / Installing MongoDB Shell (mongosh)..."
if ! command -v mongosh &> /dev/null; then
    curl -sLo /tmp/mongodb-mongosh.deb https://downloads.mongodb.com/compass/mongodb-mongosh_2.3.8_amd64.deb
    sudo dpkg -i /tmp/mongodb-mongosh.deb
    rm -f /tmp/mongodb-mongosh.deb
fi

echo "Configuring default psql connection settings..."
grep -qxF 'export PGHOST=localhost' ~/.bashrc || echo 'export PGHOST=localhost' >> ~/.bashrc
grep -qxF 'export PGPORT=5432' ~/.bashrc || echo 'export PGPORT=5432' >> ~/.bashrc
grep -qxF 'export PGUSER=admin' ~/.bashrc || echo 'export PGUSER=admin' >> ~/.bashrc
grep -qxF 'export PGPASSWORD=LeaguePassword2026' ~/.bashrc || echo 'export PGPASSWORD=LeaguePassword2026' >> ~/.bashrc
grep -qxF 'export PGDATABASE=sports_db' ~/.bashrc || echo 'export PGDATABASE=sports_db' >> ~/.bashrc

echo "================================================================="
echo "Codespace tools installed and configured successfully!"
echo "  - PostgreSQL: psql (configured for sports_db)"
echo "  - MongoDB:    mongosh"
echo "  - Python:     $(python --version)"
echo "  - Pip:        $(pip --version)"
echo "  - Libraries:  psycopg2-binary, pandas, streamlit"
echo "================================================================="
