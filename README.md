# Repositorio Personal de Guías y Documentación

Este repositorio contiene guías y manuales técnicos para la administración de sistemas, automatización, infraestructura e Inteligencia Artificial local.

---

## 📂 Índice de Contenidos por Categorías

### 🛠️ Administración y Mantenimiento de Sistemas
Documentación relacionada con la optimización, limpieza y mantenimiento de sistemas operativos Debian/Linux.

*   📖 **[Guía de Limpieza del Sistema](./guia_limpieza_sistema.md)**: Manual detallado para la desinstalación completa de programas, depuración de dependencias huérfanas, purga de configuraciones residuales (estado `rc`) y saneamiento del espacio de usuario (`~/.config`, `~/.cache`, `~/.local/share`).

---

### 🤖 Infraestructura de Inteligencia Artificial (IA)
Guías sobre el despliegue de modelos de lenguaje en local, orquestación, integración de agentes y Model Context Protocol (MCP).

*   📖 **[Entorno Local de Auditoría IA (OpenCode + Ollama)](./INFRAESTRUCTURA_IA_LOCAL.md)**: Explicación de la arquitectura de aislamiento entre el Host (Ollama local) y la máquina de auditoría (LXC/VM Kali Linux), configuración del Model Context Protocol (MCP) vía SSH y mejores prácticas para el flujo de trabajo de auditorías.

---

## ⚙️ Cómo utilizar este repositorio
Para añadir nuevas guías:
1. Coloca tu archivo `.md` en la raíz de esta carpeta.
2. Abre este `README.md` y asócialo a la categoría correspondiente en formato de enlace relativo: `[Nombre de la Guía](./nombre_archivo.md)`.
