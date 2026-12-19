# Azure Three-Tier To-Do Application Infrastructure

Infrastructure as Code (IaC) for deploying a To-Do web application on Microsoft Azure using Terraform.

## Project Overview

This project provisions the Azure infrastructure for a To-Do application. It separates the user interface, backend API and database into distinct layers and uses private networking where appropriate.

- **Frontend:** A Linux virtual machine runs Nginx to serve the built web interface and forward API requests.
- **Backend:** A separate Linux virtual machine runs the Python API on port `8000`.
- **Database:** Azure SQL Database stores application data.
- **Security and administration:** Azure Key Vault provides database credentials, a managed identity allows the backend to retrieve them, and Azure Bastion provides administrative VM access.
- **Public entry point:** An Azure Load Balancer routes HTTP traffic to the frontend VM.

## Architecture

```text
                         Internet / User Browser
                                   |
                                   | HTTP :80
                                   v
                     Azure Load Balancer (Public IP)
                                   |
                                   v
                         Frontend Linux VM
                         Nginx + Built Web UI
                                   |
                            /api requests
                                   | Private IP :8000
                                   v
                         Backend Linux VM
                             Python API
                            /           \                         v           v
                     Azure Key Vault   Azure SQL Database
                     (DB credentials)  (application data)

 Admin --> Azure Bastion (dedicated subnet) --> SSH to private VMs
```

> **Note:** The diagram describes logical request paths. Key Vault is used to retrieve database credentials; it is not a proxy for database queries.

## Azure Resources

| Component | Purpose |
| --- | --- |
| Resource Group | Groups the application's Azure resources. |
| Virtual Network | Provides private network connectivity. |
| Frontend Subnet | Hosts the frontend VM network interface. |
| Backend Subnet | Hosts the backend VM network interface. |
| `AzureBastionSubnet` | Dedicated subnet for Azure Bastion. |
| Network Security Groups (NSGs) | Restrict traffic to approved ports and sources. |
| Azure Load Balancer | Exposes the frontend through a public IP on port `80`. |
| Frontend Linux VM | Runs Nginx and serves the web application. |
| Backend Linux VM | Runs the Python API on port `8000`. |
| Azure SQL Server and S0 Database | Host the application database. |
| Azure Key Vault | Stores database credentials and is also referenced for VM admin secrets. |
| Managed Identity | Allows the backend VM to access Key Vault without embedding database credentials in application code. |
| Azure Bastion | Provides an administrative route to private VMs. |

## Terraform Deployment Flow

Terraform determines resource creation order from dependencies. Independent resources may be created in parallel, so the following is a **logical overview**, not a guaranteed strict execution sequence.

1. **Core resources:** Create the resource group and Key Vault.
2. **Networking:** Create the virtual network and the frontend, backend and Bastion subnets.
3. **Database setup:** Create Azure SQL Server and the S0 database. Configure the `Microsoft.Sql` service endpoint on the backend subnet and the SQL virtual network rule.
4. **Administrative access:** Create Azure Bastion with its dedicated subnet and public IP.
5. **Frontend entry point:** Configure the Load Balancer, public IP, backend pool and HTTP port `80` rule.
6. **Network controls:** Create and associate NSGs and network interfaces for the two VMs.
7. **Compute:** Provision the frontend and backend Linux VMs and run their startup configuration scripts.

## VM Bootstrap and Application Setup

Both virtual machines use cloud-init templates to set up their application environments during startup.

### Frontend VM

Template: `Child_Module/azurerm_linux_virtualmachine/frontend-cloud-init.sh.tftpl`

The frontend bootstrap process:

1. Installs Node.js and Nginx.
2. Retrieves the frontend source code from the application repository.
3. Builds the web user interface.
4. Configures Nginx to provide the frontend and reverse-proxy API calls.

Nginx configuration template:

`Child_Module/azurerm_linux_virtualmachine/frontend-nginx.conf.tftpl`

Requests under `/api` are forwarded to the **backend VM's private IP on port `8000`**.

### Backend VM

Template: `Child_Module/azurerm_linux_virtualmachine/backend-cloud-init.sh.tftpl`

The backend bootstrap process:

1. Sets up the Python application environment.
2. Installs the required Python dependencies and SQL ODBC driver.
3. Starts the backend API service.
4. Uses its managed identity to retrieve database credentials from Key Vault for SQL connectivity.

## Application Request Flow

1. The user opens the application through the **Load Balancer's public IP** using HTTP on port `80`.
2. The Load Balancer forwards the request to the frontend VM.
3. Nginx serves the web interface.
4. When the frontend makes an `/api` request, Nginx proxies it to the backend VM on its **private IP, port `8000`**.
5. The backend uses database credentials obtained from Key Vault and communicates with Azure SQL Database.
6. The response returns through the backend and frontend to the user's browser.

The application's public entry point is the frontend Load Balancer; the backend API is accessed over the private network.

## Networking and Security

### Inbound access

| Destination | Allowed traffic described by this project |
| --- | --- |
| Frontend VM | HTTP on port `80`; SSH from the Bastion subnet. |
| Backend VM | API traffic on port `8000` from the frontend subnet; SSH from the Bastion subnet. |
| Azure SQL | Access configured through the backend subnet's `Microsoft.Sql` service endpoint and SQL virtual network rule. |

### Administrative access

```text
Administrator --> Azure Bastion --> SSH --> Frontend / Backend VM
```

Azure Bastion provides SSH access without requiring separate public IP addresses on the application VMs.

### Credentials and identity

- Database credentials are stored in Azure Key Vault.
- The backend VM uses its managed identity to retrieve the credentials.
- Terraform also references Key Vault secrets for VM administrator credentials.
- **Important prerequisite:** The administrator credential secrets must exist before VM provisioning if they are not created elsewhere. The described modules do not create those secrets.

## Repository Files Referenced

```text
TODO APP/
|-- Parent_Module/
|   `-- Env/
|       `-- Dev/
|           `-- main.tf
`-- Child_Module/
    `-- azurerm_linux_virtualmachine/
        |-- data.tf
        |-- frontend-cloud-init.sh.tftpl
        |-- backend-cloud-init.sh.tftpl
        `-- frontend-nginx.conf.tftpl
```

- `Parent_Module/Env/Dev/main.tf`: Main development-environment infrastructure wiring.
- `Child_Module/azurerm_linux_virtualmachine/data.tf`: Terraform data lookup configuration for the VM module.
- `frontend-cloud-init.sh.tftpl`: Frontend VM startup configuration.
- `backend-cloud-init.sh.tftpl`: Backend VM startup configuration.
- `frontend-nginx.conf.tftpl`: Nginx frontend serving and API reverse-proxy configuration.

> This tree lists the files discussed in the project description, not necessarily every file in the repository.

## Important Deployment Considerations

1. **Key Vault secrets:** Ensure the VM administrator secrets referenced by Terraform already exist before deployment.
2. **HTTP only in the described configuration:** The Load Balancer and frontend setup are shown using port `80`. HTTPS on port `443` is **not configured** in the provided description.
3. **Private backend access:** Keep API port `8000` restricted to the frontend subnet as specified by the NSG rules.
4. **Provisioning dependencies:** Terraform may create independent resources in parallel. Resource dependencies must be correctly declared in the actual configuration.
5. **Production hardening:** HTTPS, secret lifecycle management, monitoring and further security reviews are recommended before public production use. These are recommendations, not features claimed to be implemented.

## Summary

This Terraform project deploys a layered To-Do application on Azure. A public Load Balancer receives browser requests, Nginx serves the frontend and proxies API calls to a private backend VM, and the backend accesses Azure SQL Database using credentials from Key Vault. NSGs control network traffic, and Azure Bastion supports administrative access without directly exposing the VMs to public SSH connections.
