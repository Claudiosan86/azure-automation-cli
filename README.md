## 🛡️ Security Considerations (NSG)

This project is designed for **Sandbox/Ephemeral environments** to support Dev and QA teams.
* **SSH Access (Port 22):** Currently open to `0.0.0.0/0` to allow immediate access for distributed teams.
* **Recommendation:** For production environments, it is highly recommended to restrict access to specific Corporate VPN IPs or deploy **Azure Bastion** for secure, browser-based access.
