#!/bin/bash
# ==============================================================================
# Script de Instalación y Actualización Automática de Entorno DevOps/Sec IA
# ==============================================================================
# Este script inicializa las carpetas, sincroniza las skills de ciberseguridad
# y asegura la persistencia de las configuraciones y tareas programadas.
# ==============================================================================

set -e

SKILLS_DIR_CLAUDE="$HOME/.claude/skills"
SKILLS_DIR_AGY="$HOME/.agents/skills"
OPENCODE_CONFIG_DIR="$HOME/.config/opencode"
LOCAL_BIN_DIR="$HOME/.local/bin"
SCRIPT_PATH="$HOME/.local/state/opencode/update_skills.sh"

echo "=== [$(date)] Iniciando mantenimiento/instalación de infraestructura IA ==="

# 1. Asegurar la existencia de directorios clave
mkdir -p "$SKILLS_DIR_CLAUDE"
mkdir -p "$SKILLS_DIR_AGY"
mkdir -p "$OPENCODE_CONFIG_DIR"
mkdir -p "$LOCAL_BIN_DIR"
mkdir -p "$(dirname "$SCRIPT_PATH")"

# 2. Descarga y sincronización de base de conocimiento (Skills)
echo "Sincronizando skills de ciberseguridad..."
TMP_DIR=$(mktemp -d)
if git clone --depth 1 https://github.com/briiirussell/cybersecurity-skills.git "$TMP_DIR" >/dev/null 2>&1; then
    # Sincronizar limpiando archivos eliminados en origen
    rsync -aq --delete "$TMP_DIR/skills/" "$SKILLS_DIR_CLAUDE/"
    rsync -aq --delete "$TMP_DIR/skills/" "$SKILLS_DIR_AGY/"
    echo "✔ Skills sincronizadas con éxito."
else
    echo "⚠ Error al conectar con el repositorio de skills. Manteniendo versión local."
fi
rm -rf "$TMP_DIR"

# 3. Asegurar la existencia de plantillas de configuración MCP
# Si el usuario no tiene los archivos MCP creados, genera una plantilla
MCP_TEMPLATE='{
  "mcpServers": {
    "mcp-server-ssh": {
      "command": "npx",
      "args": [
        "-y",
        "@aiondadotcom/mcp-ssh"
      ],
      "env": {
        "SSH_HOST": "<KALI_LINUX_IP>",
        "SSH_USERNAME": "<KALI_LINUX_USER>",
        "SSH_PASSWORD": "<KALI_LINUX_PASSWORD_OR_KEY_PATH>"
      }
    },
    "mcp-server-filesystem": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-filesystem",
        "/home/eddy/Documentos/audits",
        "/var/log/audit"
      ]
    }
  }
}'

# Crear plantilla global para OpenCode si no existe
if [ ! -f "$HOME/mcp_kali_config.json" ]; then
    echo "$MCP_TEMPLATE" > "$HOME/mcp_kali_config.json"
    echo "✔ Plantilla mcp_kali_config.json generada en el Home."
fi

# Crear plantilla local para agy si no existe
if [ ! -f "$HOME/.agents/mcp_config.json" ]; then
    echo "$MCP_TEMPLATE" > "$HOME/.agents/mcp_config.json"
    echo "✔ Plantilla mcp_config.json generada en .agents/."
fi

# 4. Asegurar auto-registro del Cron Job
CRON_JOB="0 0 * * * $SCRIPT_PATH >> $HOME/.local/state/opencode/update_skills.log 2>&1"
if ! crontab -l 2>/dev/null | grep -qF "$SCRIPT_PATH"; then
    echo "Registrando script en crontab para ejecución diaria a medianoche..."
    (crontab -l 2>/dev/null; echo "$CRON_JOB") | crontab -
    echo "✔ Tarea cron registrada."
else
    echo "✔ El cron job ya está registrado."
fi

echo "=== [$(date)] Proceso finalizado con éxito ==="
