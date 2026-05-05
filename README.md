# NSW Local Council Policy Assistant

A Copilot Studio declarative agent that helps all NSW Local Government Authority (LGA) staff quickly and accurately find answers from NSW legislation and official government guidance — covering privacy, information access, council governance, complaints handling, and more.

---

## What It Does

Any council employee can ask policy and compliance questions. The agent draws on these official sources:

| Source | Legislation / Topic |
|---|---|
| **IPC NSW** | Privacy and Personal Information Protection Act 1998 (PPIP Act) |
| **IPC NSW** | Health Records and Information Privacy Act 2002 (HRIP Act) |
| **IPC NSW** | Government Information (Public Access) Act 2009 (GIPA Act) |
| **OAIC** | Federal privacy context, Australian Privacy Principles |
| **Office of Local Government NSW** | Local Government Act 1993, governance, financial management, compliance |
| **NSW Ombudsman** | Complaints handling, maladministration, Public Interest Disclosures |

The agent is scoped to these NSW government sources and will not provide advice outside them.

---

## Prerequisites

- **Microsoft 365 Copilot** licence (for declarative agent deployment)
- **Copilot Studio** access with a Power Platform environment URL
- **Power Platform CLI (`pac`)** — installed at `%LOCALAPPDATA%\Microsoft\PowerAppsCLI\pac.launcher.exe`
  - Already installed if you've run the project setup
  - Verify: `pac.launcher.exe --version`

---

## Project Structure

```
NSWPolicyAgent/
├── agent/
│   ├── declarative-agent.json    # M365 Copilot manifest (spec / reference)
│   ├── instructions.md           # Full agent system prompt
│   ├── knowledge-sources.md      # URL registry with depth guidance
│   └── copilot-template.yaml     # pac deployment template (generated — see below)
├── solution/                     # Power Platform solution project (pac)
│   ├── solution.cdsproj
│   └── src/Other/Solution.xml
├── scripts/
│   ├── setup-auth.ps1            # Authenticate pac to your environment
│   ├── extract-template.ps1      # Extract YAML template from existing copilot
│   └── deploy.ps1                # Full deployment script
├── .env.example                  # Environment config template
├── .gitignore
└── README.md
```

---

## Deployment via pac (Power Platform CLI)

### Step 1 — Configure environment

```powershell
# Copy and fill in your Power Platform environment details
Copy-Item .env.example .env
notepad .env
```

Required values in `.env`:
```
PP_ENVIRONMENT_URL=https://your-org.crm6.dynamics.com
PP_TENANT_ID=your-azure-tenant-id
```

### Step 2 — Authenticate

```powershell
# Interactive login (browser device code)
.\scripts\setup-auth.ps1 -DeviceCode

# OR service principal (for CI/CD pipelines)
.\scripts\setup-auth.ps1 -ServicePrincipal
```

### Step 3 — First-time: create agent in Copilot Studio UI

Use `agent/declarative-agent.json` and `agent/instructions.md` as the specification to create the agent in [Copilot Studio](https://copilotstudio.microsoft.com/). This only needs to be done once to bootstrap the agent.

### Step 4 — Extract the deployment template

Once the agent exists in Copilot Studio, extract its template for future CLI deployments:

```powershell
.\scripts\extract-template.ps1 -BotId nswlga_NSWLocalCouncilPolicyAssistant
```

This writes `agent/copilot-template.yaml` — commit this file to source control.

### Step 5 — Deploy (all future deployments)

```powershell
# Deploy via solution import
.\scripts\deploy.ps1

# Deploy fresh agent to a new environment from template
.\scripts\deploy.ps1 -CreateNew

# Deploy and publish in one step
.\scripts\deploy.ps1 -Publish
```

### Check deployment status

```powershell
$pac = "$env:LOCALAPPDATA\Microsoft\PowerAppsCLI\pac.launcher.exe"
& $pac copilot status --bot nswlga_NSWLocalCouncilPolicyAssistant
& $pac copilot list --environment https://your-org.crm6.dynamics.com
```

---

## Adding Legislation Text Directly (PDF Upload)

The NSW legislation website (`legislation.nsw.gov.au`) blocks all crawler access, so Act text cannot be added via URL. To enable the agent to answer directly from the text of a specific Act:

1. Go to `legislation.nsw.gov.au` in your browser and find the Act
2. Download the current in-force version as a **PDF**
3. In Copilot Studio → your agent → **Knowledge** → **Add knowledge** → **Files**
4. Upload the PDF

The agent can then answer questions directly from the uploaded text. This is the recommended approach for the *Local Government Act 1993*, *Environmental Planning and Assessment Act 1979*, or any other Act not covered by the URL knowledge sources.

---

## Testing the Agent

After deployment, test with these sample queries:

```
What are a council's key obligations under the Local Government Act 1993?
What are the 12 Information Protection Principles under the PPIP Act?
How does the GIPA Act affect how we share data with other councils?
What information must we proactively release under the GIPA Act?
A resident has made a privacy complaint — what is the process?
An employee wants to make a Public Interest Disclosure — what are our obligations?
How should our council handle a complaint about a staff member's conduct?
```

Expected behaviour: the agent cites official NSW government sources in every response and declines to answer questions outside the defined scope.

---

## Knowledge Sources

All knowledge sources are managed in [`agent/knowledge-sources.md`](agent/knowledge-sources.md).

### Active sources (7 URLs)

| URL | Covers |
|-----|--------|
| `https://www.ipc.nsw.gov.au/` | IPC NSW — all legislation overview |
| `https://www.ipc.nsw.gov.au/privacy` | PPIP Act 1998, HRIP Act 2002 |
| `https://www.ipc.nsw.gov.au/information-access` | GIPA Act 2009 |
| `https://www.oaic.gov.au/` | OAIC — federal/comparative context |
| `https://www.olg.nsw.gov.au/` | Office of Local Government NSW |
| `https://www.olg.nsw.gov.au/councils` | Local Government Act, governance, compliance |
| `https://www.ombo.nsw.gov.au/` | NSW Ombudsman — complaints, PIDs |

### Adding new knowledge sources

Copilot Agent Builder enforces a **maximum of 2 path segments** after the domain. See [`agent/knowledge-sources.md`](agent/knowledge-sources.md) for the full rules and a list of candidate future sources.

---

## Licence & Disclaimer

This agent provides **guidance only** based on publicly available NSW government resources. It does not constitute legal advice. Users should consult the [Office of Local Government NSW](https://www.olg.nsw.gov.au/), the [Information and Privacy Commission NSW](https://www.ipc.nsw.gov.au/), or the [NSW Ombudsman](https://www.ombo.nsw.gov.au/) for complex matters.
