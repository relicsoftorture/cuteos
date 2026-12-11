# PUPPYOS 3.36.4

- Install the bundled Realtek 2.5GbE NIC driver as the very first playbook task, before CuteOS service, debloat, network, or performance changes.
- Remove the duplicate late NIC installation from the apps-and-tools stage.
- Validate all PowerShell scripts for syntax errors in Windows CI.
- Fix the PUPPYTOOL CI compiler paths and validate the playbook's NIC-first ordering.
- Trigger APBX packaging when any shipped configuration, executable, documentation, or image changes.
