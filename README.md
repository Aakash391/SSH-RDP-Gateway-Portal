# Centralized SSH & RDP Access Gateway

## Overview

The Centralized SSH & RDP Access Gateway provides a unified, browser-based platform for securely accessing remote Linux servers and desktop environments through a centralized authentication and authorization layer.

Built on Apache Guacamole, the service integrates OpenLDAP for centralized identity management, PostgreSQL for connection configuration and role-based access control (RBAC), and dedicated non-personal accounts (NPAs) for target system authentication.

The architecture separates user identity, resource authorization and target system credentials, enabling controlled remote access without requiring users to manage individual target system credentials or install native SSH and RDP clients.

The infrastructure is containerized using Docker and orchestrated through Docker Compose, providing consistent, modular and reproducible deployments.

## Key Features

- Centralized browser-based SSH and RDP access.
- LDAP-based authentication and identity management.
- Group-based role-based access control (RBAC).
- LDAP access control lists (ACLs) for restricted directory visibility.
- Non-personal account-based target system authentication.
- Separation of authentication, authorization and target credentials.
- Environment-based credential management.
- Independent LDAP password provisioning and rotation.
- Network-level separation of infrastructure components.
- Persistent storage for directory services and access configurations.
- Containerized infrastructure deployment.

## System Architecture

```mermaid
flowchart TD
    U["End User - Web Browser"]

    subgraph Gateway Layer
        G["Apache Guacamole"]
        D["guacd"]
    end

    subgraph Identity and Authorization Layer
        L["OpenLDAP"]
        P[("PostgreSQL")]
    end

    subgraph Target Infrastructure
        S1["Linux Server 1"]
        S2["Linux Server 2"]
        R["Linux Desktop"]
    end

    U -->|"Web Access"| G
    G -->|"Authentication and Group Resolution"| L
    G -->|"Connection Configuration and RBAC"| P
    G -->|"Guacamole Protocol"| D
    D -->|"SSH - NPA"| S1
    D -->|"SSH - NPA"| S2
    D -->|"RDP - NPA"| R
```

### Architecture Components

| Component | Responsibility |
|---|---|
| Apache Guacamole | Browser-based access portal, authentication integration, authorization and session management |
| guacd | Protocol proxy responsible for establishing SSH and RDP connections |
| OpenLDAP | Centralized user authentication, directory management and group membership |
| PostgreSQL | Persistent storage for connection configurations and access permissions |
| Linux SSH Servers | Remote Linux environments accessible through SSH |
| Linux Desktop | Graphical desktop environment accessible through RDP |
| Docker Compose | Service orchestration, networking and infrastructure configuration |

## Technology Stack

| Technology | Purpose |
|---|---|
| Apache Guacamole 1.6.0 | Clientless remote access gateway |
| guacd 1.6.0 | Remote access protocol proxy |
| OpenLDAP | Directory and identity management |
| PostgreSQL 16 | Connection configuration and authorization storage |
| OpenSSH | Remote shell access |
| XRDP | Remote desktop connectivity |
| XFCE | Linux desktop environment |
| Docker | Containerized infrastructure |
| Docker Compose | Multi-container service orchestration |
| Bash | Credential provisioning and infrastructure initialization |
| LDIF | LDAP directory and access control configuration |

## Authentication and Authorization

The gateway implements a layered access management model that separates user authentication, resource authorization and target system authentication.

### User Authentication

OpenLDAP serves as the centralized identity provider.

Users authenticate to the gateway using their individual LDAP credentials. User identities and group memberships are maintained independently of the target infrastructure.

LDAP access control lists restrict directory visibility and govern access to directory entries.

### Resource Authorization

PostgreSQL stores connection definitions and group-level access permissions.

Apache Guacamole resolves the authenticated user's LDAP group memberships and evaluates the corresponding connection permissions configured in PostgreSQL.

Access is assigned through group membership rather than direct user-level connection permissions, simplifying access management and supporting centralized access governance.

### Target System Authentication

Remote connections are established using dedicated non-personal accounts configured on the target systems.

LDAP credentials are used exclusively for gateway authentication and are not forwarded to SSH or RDP targets.

Target system credentials are managed independently of individual user identities.

## Access Control Model

The reference deployment includes the following access groups:

| LDAP Group | Authorized Resources | Protocol |
|---|---|---|
| SSH Users | Linux Server 1, Linux Server 2 | SSH |
| Desktop Users | Linux Desktop | RDP |

Users inherit resource access through their assigned LDAP groups.

The architecture supports the addition of new users, groups and target resources without requiring changes to the core gateway implementation.

### Access Management Layers

| Layer | Access Control Mechanism |
|---|---|
| Gateway Authentication | LDAP user credentials |
| Directory Access | OpenLDAP ACLs |
| Resource Authorization | Group-based permissions stored in PostgreSQL |
| Target Authentication | Dedicated non-personal accounts |
| Network Connectivity | Docker network configuration |

## Operational Workflow

1. The user accesses the Apache Guacamole portal through a web browser.
2. Guacamole authenticates the user against OpenLDAP.
3. The authenticated user's LDAP group memberships are resolved according to the configured directory access controls.
4. Guacamole evaluates group-based connection permissions stored in PostgreSQL.
5. Authorized remote resources are made available to the user.
6. Upon connection initiation, Guacamole forwards the connection request to guacd.
7. guacd establishes an SSH or RDP session using the configured non-personal account.
8. The remote session is delivered to the user's browser through the gateway.

```mermaid
sequenceDiagram
    actor User
    participant G as Apache Guacamole
    participant L as OpenLDAP
    participant P as PostgreSQL
    participant D as guacd
    participant T as Target System

    User->>G: Submit LDAP credentials
    G->>L: Authenticate user
    L-->>G: Authentication result
    G->>L: Resolve group memberships
    L-->>G: Authorized group identifiers
    G->>P: Evaluate connection permissions
    P-->>G: Authorized connections
    G-->>User: Provide authorized resources
    User->>G: Initiate remote connection
    G->>D: Connection configuration
    D->>T: Authenticate using NPA
    T-->>D: Remote session
    D-->>G: Session data
    G-->>User: Browser-based remote session
```

Remote sessions are mediated through the gateway, eliminating the requirement for direct client connectivity to target systems.

## Credential Management

Deployment credentials are externalized through environment variables and maintained in a local `.env` file.

LDAP identity provisioning is separated from password provisioning:

- LDIF files define directory structures, user identities, group memberships and access controls.
- The password provisioning script configures user credentials through the LDAP Password Modify extended operation.
- OpenLDAP manages password storage according to its configured password-hashing scheme.

The credential management workflow supports LDAP password provisioning and rotation without modifying user identities, group memberships or resource permissions.

The `.env` file must not be committed to version control. A credential-free `.env.example` file is provided as a deployment configuration reference.

## Deployment

### Prerequisites

Ensure the following requirements are satisfied before deploying the infrastructure:

- Docker Engine or Docker Desktop
- Docker Compose V2
- Git
- A modern web browser
- Sufficient CPU, memory and disk resources to run the gateway and target infrastructure
- Availability of the configured gateway HTTP port

### 1. Clone the Repository

```bash
git clone <repository-url>
cd <repository-directory>
```

### 2. Configure Environment Variables

Create a local environment configuration file using the provided template.

**Linux / macOS**

```bash
cp .env.example .env
```

**Windows PowerShell**

```powershell
Copy-Item .env.example .env
```

Configure the required deployment parameters and credentials in `.env`, including:

- LDAP administrator credentials
- LDAP user credentials
- PostgreSQL database configuration and credentials
- SSH non-personal account credentials
- RDP non-personal account credentials

Ensure that all required environment variables are populated before starting the infrastructure.

### 3. Initialize the PostgreSQL Schema

Apache Guacamole requires its database schema to be initialized before the PostgreSQL authentication and authorization extension can operate.

Generate the schema using the initialization utility provided by the Apache Guacamole Docker image.

**Linux / macOS**

```bash
mkdir -p postgres/init

docker run --rm \
    guacamole/guacamole:1.6.0 \
    /opt/guacamole/bin/initdb.sh \
    --postgresql \
    > postgres/init/001-guacamole.sql
```

**Windows PowerShell**

```powershell
New-Item -ItemType Directory -Force postgres/init

docker run --rm guacamole/guacamole:1.6.0 /opt/guacamole/bin/initdb.sh --postgresql |
    Set-Content -Encoding ascii postgres/init/001-guacamole.sql
```

The generated SQL file contains the database schema required by the corresponding Apache Guacamole version.

PostgreSQL executes the initialization scripts during the first startup of an empty database volume.

If the generated schema is already provided in the repository, this step can be skipped.

### 4. Start the Infrastructure

Build and start all infrastructure services:

```bash
docker compose up -d --build
```

Verify the service status:

```bash
docker compose ps
```

The deployment consists of the following services:

| Service | Function |
|---|---|
| `guacamole` | Web-based access gateway |
| `guacd` | Remote access protocol proxy |
| `openldap` | Identity and directory services |
| `postgres` | Configuration and authorization database |
| `ssh-server-1` | SSH target system |
| `ssh-server-2` | SSH target system |
| `linux-desktop` | RDP target system |

Ensure that OpenLDAP and PostgreSQL have completed initialization before proceeding.

### 5. Initialize the LDAP Directory

Import the directory configuration defined in `01-directory.ldif`.

```bash
docker compose exec openldap ldapadd -x -H ldap://localhost:389 -D "cn=admin,dc=gateway,dc=local" -W -f /bootstrap/01-directory.ldif
```

When prompted, provide the LDAP administrator password configured in `.env`.

The directory initialization creates:

- Organizational units for users and groups.
- LDAP user identities.
- SSH and desktop access groups.
- Group membership associations.

The resulting directory structure is:

```text
dc=gateway,dc=local
├── ou=users
│   ├── uid=bob
│   └── uid=alice
└── ou=groups
    ├── cn=SSH Users
    └── cn=Desktop Users
```

This operation is required only when initializing a new LDAP directory. Skip this step if the directory has already been provisioned automatically or exists in a persistent volume.

### 6. Configure LDAP Access Controls

Apply the LDAP access control configuration defined in `group-access-control.ldif`.

```bash
docker compose exec openldap ldapmodify -Y EXTERNAL -H ldapi:/// -f /bootstrap/group-access-control.ldif
```

This operation updates the OpenLDAP server configuration through its local IPC interface using SASL EXTERNAL authentication.

The configured access controls govern directory visibility and restrict group information according to the defined LDAP access policies.

LDAP ACLs and Guacamole RBAC operate independently:

- LDAP ACLs control access to directory information.
- Guacamole RBAC controls access to remote resources.

The ACL configuration must permit the directory operations required for gateway authentication and group membership resolution.

### 7. Provision LDAP User Credentials

Execute the password provisioning script:

```bash
docker compose exec -T openldap bash /bootstrap/set-passwords.sh
```

The script reads the required LDAP credentials supplied through the deployment environment and configures user passwords using the `ldappasswd` utility.

This separates credential management from static directory configuration and prevents plaintext passwords from being embedded in LDIF files.

The script can also be executed subsequently to rotate existing LDAP user passwords.

### 8. Verify LDAP Configuration

Verify that the configured LDAP users can authenticate successfully.

**SSH access user**

```bash
docker compose exec openldap ldapwhoami -x -H ldap://localhost:389 -D "uid=bob,ou=users,dc=gateway,dc=local" -W
```

**Desktop access user**

```bash
docker compose exec openldap ldapwhoami -x -H ldap://localhost:389 -D "uid=alice,ou=users,dc=gateway,dc=local" -W
```

Provide the corresponding user password configured in `.env`.

Successful authentication returns the distinguished name of the authenticated user.

Verify LDAP group resolution:

```bash
docker compose exec openldap ldapsearch -x -LLL -H ldap://localhost:389 -D "uid=bob,ou=users,dc=gateway,dc=local" -W -b "ou=groups,dc=gateway,dc=local" "(member=uid=bob,ou=users,dc=gateway,dc=local)" cn
```

The result should include the SSH access group associated with the authenticated user.

### 9. Configure Remote Connections and Access Permissions

Access the Apache Guacamole administration interface using the administrative credentials and configure the required remote connections.

#### Connection Configuration

| Connection | Protocol | Hostname | Port |
|---|---|---|---|
| Linux Server 1 | SSH | `ssh-server-1` | 22 |
| Linux Server 2 | SSH | `ssh-server-2` | 22 |
| Linux Desktop | RDP | `linux-desktop` | 3389 |

Configure each connection with the corresponding non-personal account credentials defined in `.env`.

Target hostnames are resolved through Docker's internal service discovery mechanism.

Ensure that the connection names and protocols match those defined in `rbac.sql`.

#### Configure Role-Based Access Control

After creating the required remote connections, execute the `rbac.sql` script from the repository root.

**Linux / macOS**

```bash
docker compose exec -T postgres psql \
    -U guacamole_user \
    -d guacamole_db \
    -v ON_ERROR_STOP=1 \
    < postgres/rbac.sql
```

**Windows PowerShell**

```powershell
Get-Content -Raw postgres/rbac.sql |
    docker compose exec -T postgres psql -U guacamole_user -d guacamole_db -v ON_ERROR_STOP=1
```

The script performs the following operations:

- Creates database-side references to the existing LDAP groups.
- Registers the groups within Guacamole's user-group permission model.
- Assigns group-based connection permissions.

The resulting access permissions are:

| Group | Connection Permissions |
|---|---|
| SSH Users | READ permission on Linux Server 1 and Linux Server 2 |
| Desktop Users | READ permission on Linux Desktop |

The group identifiers configured in PostgreSQL must match the group identifiers resolved from OpenLDAP.

User identities and group memberships remain managed through LDAP. Direct user-level connection permissions are not required.

**The RBAC script must be executed after creating the remote connections**, as permission assignments reference existing connection records in PostgreSQL.

#### Verify Access Permissions

Connect to PostgreSQL:

```bash
docker compose exec postgres psql -U guacamole_user -d guacamole_db
```

Verify the configured group-based permissions:

```sql
SELECT
    e.name AS group_name,
    c.connection_name,
    c.protocol,
    p.permission
FROM guacamole_connection_permission p
JOIN guacamole_entity e
    ON p.entity_id = e.entity_id
JOIN guacamole_connection c
    ON c.connection_id = p.connection_id
WHERE e.type = 'USER_GROUP'
ORDER BY e.name, c.connection_name;
```

The expected permission configuration is:

| Group | Connection | Protocol | Permission |
|---|---|---|---|
| Desktop Users | Linux Desktop | rdp | READ |
| SSH Users | Linux Server 1 | ssh | READ |
| SSH Users | Linux Server 2 | ssh | READ |

For fresh database installations using Guacamole's standard schema, the initial administrative account must be secured before exposing the gateway to users.

### 10. Access the Gateway

Open the gateway in a web browser:

```text
http://localhost:8080/guacamole/
```

Authenticate using the configured LDAP credentials.

The gateway provides access to remote resources according to the authenticated user's group memberships and assigned permissions.

#### Access Verification

| Access Group | SSH Server 1 | SSH Server 2 | Linux Desktop |
|---|---|---|---|
| SSH Users | Allowed | Allowed | Denied |
| Desktop Users | Denied | Denied | Allowed |

Verify both authorized and unauthorized access scenarios to confirm that group-based resource authorization is operating correctly.

## Deployment Lifecycle

```mermaid
flowchart TD
    A["Clone Repository"] --> B["Configure Environment Variables"]
    B --> C["Generate PostgreSQL Schema"]
    C --> D["Build and Start Infrastructure"]
    D --> E["Initialize LDAP Directory"]
    E --> F["Apply LDAP Access Controls"]
    F --> G["Provision LDAP Credentials"]
    G --> H["Verify LDAP Authentication"]
    H --> I["Configure Connections and RBAC"]
    I --> J["Access Gateway"]
```

Directory initialization, database initialization and initial permission provisioning are first-time deployment operations.

Existing persistent volumes retain the provisioned configurations across subsequent container restarts and recreation.

## Service Management

### View Service Status

```bash
docker compose ps
```

### View Infrastructure Logs

```bash
docker compose logs -f
```

### View Individual Service Logs

```bash
docker compose logs -f guacamole
docker compose logs -f guacd
docker compose logs -f openldap
docker compose logs -f postgres
```

### Rotate LDAP User Credentials

Update the corresponding credentials in `.env` and ensure that the updated environment variables are supplied to the password provisioning script.

For deployments that inject credentials through the OpenLDAP service's Compose environment:

```bash
docker compose up -d --no-deps openldap
```

Once OpenLDAP is ready:

```bash
docker compose exec -T openldap bash /bootstrap/set-passwords.sh
```

Password rotation does not require changes to LDAP group memberships or Guacamole resource permissions.

### Stop the Infrastructure

```bash
docker compose down
```

### Start the Existing Infrastructure

```bash
docker compose up -d
```

### Persistent Storage

LDAP directory data, LDAP server configuration and PostgreSQL data are maintained through persistent Docker volumes.

Normal container restarts and recreation preserve the stored configuration.

Removing persistent volumes may permanently delete directory entries, access control configurations, connection definitions and resource permissions.

## Security Considerations

The gateway architecture incorporates the following security principles:

- Separation of personal identities and target system credentials.
- Centralized authentication and authorization.
- Group-based resource access management.
- Restricted LDAP directory visibility through ACLs.
- Least-privilege access assignment.
- Externalized credential configuration.
- Network-level infrastructure separation.
- Independent LDAP credential lifecycle management.

The reference deployment is intended for controlled environments. Production deployments require additional security controls, including:

- HTTPS termination for browser-to-gateway communication.
- TLS-protected LDAP communication.
- Managed secret storage and automated credential rotation.
- Multi-factor authentication.
- Centralized audit logging and session monitoring.
- Target system privilege restrictions.
- Infrastructure monitoring, backup and disaster recovery.
- Network security policies and service exposure restrictions.

Environment variables must be treated as sensitive configuration and protected from unauthorized access.

## Extensibility

The modular architecture supports further integration and expansion, including:

- Additional SSH and RDP target systems.
- Enterprise LDAP and Active Directory integration.
- Single sign-on and multi-factor authentication.
- Centralized secrets management.
- Automated identity and connection provisioning.
- Dynamic resource access policies.
- Session recording and centralized auditing.
- High-availability infrastructure deployment.

The separation of identity management, resource authorization, protocol handling and target infrastructure enables independent scaling and evolution of each architectural layer.