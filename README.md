# Postgresql_Installer


This repository contains scripts and resources to automate the installation and configuration of PostgreSQL 17, pgAdmin4, and related components.  
It also includes a process to restore specific database backups automatically.

---

## Executable Process

### 1. `OMNICheck_DB_Runner.exe`

When executed, this installer performs the following steps in sequence:

1. **Installs PostgreSQL 17**
   - Sets up the PostgreSQL database server.
   - Ensures the necessary environment paths are configured.

2. **Installs pgAdmin4**
   - Installs the PostgreSQL administration and management tool.
   - Provides a graphical interface to manage databases.

3. **Installs psqlODBC and configures pgAdmin4 template**
   - Installs the PostgreSQL ODBC driver.
   - Applies the `pgadmin4.db` template configuration for smooth connectivity and management.

4. **Restores Backup Files**
   - The following backup files are restored into PostgreSQL:
     - `mfrdb_msa_g1.backup`
     - `mfrparam_avon.backup`
     - `mfrparam_generic_250924.backup`

---

## Files in Repository

- `BackupScript.bat` → Script for automating backup operations.
- `OMNICheck_DB_Installer.iss` → Inno Setup script for building the installer.
- `PostgreSQL_Installer_FIXED.bat` → Batch script for PostgreSQL installation steps.
- `mfrdb_msa_g1.backup` → Database backup file.
- `mfrparam_avon.backup` → Database backup file.
- `mfrparam_generic_250924.backup` → Database backup file.
- `README.md` → Documentation.

---

## Usage

1. Download the repository and ensure all files are present.
2. Run `OMNICheck_DB_Runner.exe`.
3. The installation process will:
   - Install PostgreSQL 17, pgAdmin4, and psqlODBC.
   - Configure pgAdmin4 template.
   - Automatically restore the provided database backups.

Once completed, you will have a fully functional PostgreSQL setup with the required databases restored.

---

## Requirements

- Windows OS
- Administrator privileges
- Sufficient disk space for PostgreSQL and backups

---

## Notes

- Ensure no existing PostgreSQL instance is running to avoid conflicts.
- The backups restored will overwrite any existing databases with the same name.
- pgAdmin4 configuration is set up with the included template file.

---
