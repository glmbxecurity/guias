# Guía Completa de Limpieza del Sistema en Debian/Linux

Esta guía recopila los mejores comandos y prácticas para mantener tu sistema Debian limpio de paquetes huérfanos, configuraciones residuales y basura acumulada en el espacio de usuario.

---

## 1. Limpieza del Gestor de Paquetes (`apt` y `dpkg`)

El gestor de paquetes puede acumular dependencias obsoletas, archivos de instalación descargados y configuraciones de programas que ya fueron eliminados.

### A. Eliminar dependencias huérfanas
Cuando instalas un programa, este suele instalar otros paquetes necesarios (dependencias). Si desinstalas el programa principal, las dependencias pueden quedarse instaladas sin cumplir ninguna función.
```bash
sudo apt autoremove --purge
```
> [!TIP]
> El parámetro `--purge` asegura que también se eliminen los archivos de configuración asociados a esas dependencias huérfanas, no solo los binarios.

### B. Limpiar la caché de descargas de `apt`
Cada vez que instalas o actualizas un paquete, `apt` descarga el archivo `.deb` y lo guarda en `/var/cache/apt/archives/`. Esto puede consumir gigabytes con el tiempo.
* **Limpieza parcial** (borra solo archivos `.deb` obsoletos que ya no se pueden descargar):
  ```bash
  sudo apt autoclean
  ```
* **Limpieza total** (borra todos los archivos `.deb` descargados):
  ```bash
  sudo apt clean
  ```

### C. Purgar configuraciones de paquetes ya desinstalados (Estado `rc`)
Cuando desinstalas un programa con `apt remove`, sus archivos de configuración permanecen en el sistema por si vuelves a instalarlo. En `dpkg`, este estado se marca como `rc` (Remove Config).
* **Para listar los paquetes en este estado:**
  ```bash
  dpkg -l | grep '^rc'
  ```
* **Para purgarlos todos de una sola vez:**
  ```bash
  sudo apt purge $(dpkg -l | grep '^rc' | awk '{print $2}')
  ```

---

## 2. Limpieza de Archivos Residuales del Usuario (Estándar XDG)

En Linux, la mayoría de los programas modernos siguen el estándar *XDG Base Directory*, guardando sus archivos en la carpeta de inicio (`~` o `/home/usuario/`) dentro de subcarpetas específicas:

| Ruta | Propósito | ¿Se puede borrar sin peligro? |
| :--- | :--- | :--- |
| `~/.config/` | Archivos de configuración de las aplicaciones. | **Cuidado.** Borrar una carpeta aquí restablecerá esa aplicación a su estado de fábrica. |
| `~/.local/share/` | Datos persistentes creados por el usuario o app (partidas guardadas, correos, bases de datos). | **Precaución.** Puede contener datos importantes creados por las aplicaciones. |
| `~/.cache/` | Archivos temporales y de caché para acelerar el funcionamiento de las apps. | **Sí.** Se puede borrar libremente; las aplicaciones los regenerarán si los necesitan. |

### Cómo buscar y limpiar residuos manualmente:

1. **Usa `ncdu` para localizar el espacio consumido:**
   `ncdu` (NCurses Disk Usage) es una herramienta excelente para ver de forma interactiva qué carpetas ocupan más espacio en tu disco.
   ```bash
   # Instalar ncdu
   sudo apt install ncdu
   # Analizar tu carpeta personal
   ncdu ~
   ```

2. **Identificar carpetas de aplicaciones desinstaladas:**
   Si desinstalaste un programa (por ejemplo, `thunderbird`), busca su rastro en estas tres carpetas principales:
   ```bash
   rm -rf ~/.config/thunderbird
   rm -rf ~/.local/share/thunderbird
   rm -rf ~/.cache/thunderbird
   ```

> [!WARNING]
> Antes de borrar carpetas en `~/.config` o `~/.local/share`, asegúrate bien de que corresponden a un programa que ya no usas. Si borras por error la configuración de un entorno de escritorio o navegador activo, perderás tus personalizaciones o contraseñas.

---

## 3. Limpieza de Flatpak (si se utiliza)

Los paquetes Flatpak a menudo dejan dependencias y aplicaciones en desuso ocupando mucho espacio.
* **Eliminar dependencias de Flatpak no utilizadas:**
  ```bash
  flatpak uninstall --unused
  ```
* **Limpiar la caché de Flatpak:**
  ```bash
  rm -rf ~/.var/app/*/cache/*
  ```

---

## 4. Herramientas Automatizadas Recomendadas

Si prefieres no hacer todo manualmente, existen herramientas con interfaz gráfica o consola muy seguras:

1. **BleachBit**: El equivalente a CCleaner en Linux. Permite limpiar cachés, cookies, archivos temporales, logs y configuraciones tanto a nivel de usuario como de sistema (ejecutándolo con `sudo`).
   ```bash
   sudo apt install bleachbit
   ```
2. **Sweeper**: Herramienta de limpieza integrada de KDE para borrar historiales y cachés de forma sencilla.
