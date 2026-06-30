# Documentación Oficial: Entorno Local de Auditoría IA (OpenCode + Ollama)

Este documento detalla la arquitectura técnica, la configuración de bases de conocimiento (*skills*) y la integración del **Model Context Protocol (MCP)** para el despliegue de un entorno de auditoría local seguro y optimizado.

---

## 1. Propósito del Entorno y Aislamiento de Recursos

El diseño de esta infraestructura responde a la necesidad de aislar y optimizar los recursos hardware durante la ejecución de auditorías de seguridad y pruebas de intrusión:

*   **Aislamiento del Host (Motor IA)**: El modelo fundacional (`gemma4:e4b-coder`) se ejecuta en el **Host físico** mediante el servicio de usuario de Ollama (puerto `11435`). Esto permite aprovechar al máximo los recursos de aceleración (GPU/CPU/RAM) del equipo físico y evita la degradación del rendimiento del modelo de lenguaje.
*   **Aislamiento de la Máquina de Auditoría (LXC/VM - Kali Linux)**: Las herramientas de auditoría activa y explotación ofensiva (como Nmap, Metasploit, etc.) se ejecutan de manera aislada dentro de un entorno dedicado (Kali Linux). De este modo, las pruebas de estrés, escaneos intensivos o ataques de diccionario no saturan los recursos de cómputo del modelo de IA, manteniendo la latencia de inferencia en valores óptimos (sub-segundo) y protegiendo el host de exposiciones de red innecesarias.

---

## 2. Configuración de la Conexión a la VM Kali Linux

Para que las herramientas de IA (`OpenCode` y `agy`) puedan comunicarse y ejecutar comandos en tu máquina de Kali Linux, debes configurar las credenciales SSH en los archivos de configuración MCP.

### Rutas de Configuración
Debes editar los siguientes archivos de configuración e introducir los datos reales de tu máquina de Kali:

1.  **Para OpenCode (Host Global)**: [~/mcp_kali_config.json](file:///home/eddy/mcp_kali_config.json)
2.  **Para Antigravity (agy Workspace)**: [~/.agents/mcp_config.json](file:///home/eddy/.agents/mcp_config.json)

### Valores a Modificar
Localiza el bloque `"mcp-server-ssh"` en ambos archivos y reemplaza los placeholders en la sección `"env"`:

```json
      "env": {
        "SSH_HOST": "192.168.X.X",               // IP real de tu máquina de Kali Linux
        "SSH_USERNAME": "kali",                  // Tu usuario de SSH en Kali
        "SSH_PASSWORD": "tu-contraseña-o-clave"  // Contraseña de SSH (o ruta de tu clave privada)
      }
```

> [!IMPORTANT]
> Asegúrate de que el servicio SSH esté activo en Kali Linux (`sudo systemctl enable --now ssh`) y que la máquina sea accesible por red (ping) desde el Host.

---

## 3. Sistema de Skills (Bases de Conocimiento)

Las *skills* son colecciones modulares de instrucciones estructuradas en formatos legibles por máquinas (Markdown y frontmatter YAML) que amplían las capacidades de razonamiento del agente AI.

### Mecánica Técnica e Inyección de Contexto
Las skills se almacenan en el directorio global del agente (`~/.claude/skills/`). Al procesar una consulta relevante:
1.  El motor del agente realiza una búsqueda semántica de coincidencia de palabras clave basándose en los metadatos YAML.
2.  Inyecta las instrucciones técnicas directamente en la **Ventana de Contexto (Context Window)** de la sesión actual de la IA.
3.  Esto asegura que el LLM disponga de guías paso a paso, sintaxis de comandos correcta y mitigaciones de seguridad específicas del dominio en el momento de procesar la tarea, reduciendo drásticamente las alucinaciones técnicas.

### Mapeo con Frameworks (MITRE ATT&CK)
Las skills importadas corresponden a metodologías estructuradas de ciberseguridad. Cada módulo (ej. `api-audit`, `container-audit`, `owasp-audit`) mapea de forma directa con tácticas y técnicas de **MITRE ATT&CK**:
*   *Reconocimiento (TA0043)* -> Mapeado con la skill `recon` y `osint-recon`.
*   *Acceso Inicial (TA0001)* y *Ejecución (TA0002)* -> Guiados por las skills de `web-pentest` y `vuln-research`.
*   *Movimiento Lateral (TA0008)* -> Guiado por la skill `red-team-engagement`.

---

## 4. Arquitectura MCP (Model Context Protocol)

El **Model Context Protocol (MCP)** actúa como un canal seguro y estandarizado para permitir que el agente de IA interactúe de forma segura con recursos externos de manera de puente bidireccional.

### Servidores Clave:
1.  **`mcp-server-ssh`**: Funciona como un puente interactivo SSH encapsulado a través del protocolo stdio de MCP. Permite a la IA ejecutar comandos de forma remota en la máquina Kali Linux (ej. escaneos de red con Nmap) y recibir los outputs en tiempo real directamente en la interfaz del chat.
2.  **`mcp-server-filesystem`**: Conecta directorios específicos del host (como `/home/eddy/Documentos/audits` y `/var/log/audit`) con la interfaz del agente. El agente puede leer evidencias sin peligro de modificar archivos críticos fuera de las rutas delimitadas.

---

## 5. Guía de Auto-Instalación y Mantenimiento

Este entorno se gestiona mediante el script unificado de instalación y actualización [update_skills.sh](file:///home/eddy/.local/state/opencode/update_skills.sh).

### Primer despliegue en un nuevo sistema:
Si estás reinstalando este entorno o configurándolo en una máquina nueva, solo necesitas clonar tu repositorio privado y ejecutar el script:

```bash
# 1. Crear la ruta de ejecución
mkdir -p ~/.local/state/opencode/

# 2. Descargar o mover el script a su ubicación definitiva
cp update_skills.sh ~/.local/state/opencode/update_skills.sh

# 3. Dar permisos y ejecutar
chmod +x ~/.local/state/opencode/update_skills.sh
~/.local/state/opencode/update_skills.sh
```

### Acciones Automáticas del Script:
*   **Creación de Rutas**: Estructura `~/.claude/skills` y `.agents/skills` si no existen.
*   **Sincronización Git**: Descarga y clona las últimas metodologías actualizadas.
*   **Creación de Plantillas**: Genera archivos JSON de plantilla para MCP si no detecta configuraciones previas.
*   **Persistencia Cron**: Registra el script automáticamente en el `crontab` del usuario para ejecutarse cada día a medianoche.
