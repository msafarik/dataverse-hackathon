# Initial proposal \- Agentic workflow

### **Introduction**

The purpose of this document is to gather inputs from engineers on how our bug delivery workflow can be automated via AI agents. By identifying specific tasks from both the DEV and QE perspectives, we have outlined the roles, required knowledge, and execution steps for specialized AI agents. This approach aims to create a highly collaborative and efficient architecture that covers the entire lifecycle of bug delivery.

### **Agentic Workflow for DEV**

**1\. The Investigation & Root Cause Agent**

* **Role:** Analyzes the problem, assesses customer impact, and determines the root cause.  
* **Knowledge:** Jira fields, Customer Portal context, upstream repository history, and RFE vs. Bug criteria.  
* **Tools & Collaborators:** Jira API, Customer Portal API, Git (git bisect), and the \[QE\] Provisioning Agent.  
* **Workflow:** Scans Jira and Customer Portal cases to extract the exact customer environment and bug metadata. It then calls the \[QE\] Provisioning Agent to hand over the OS and architecture details, instantly getting a fully provisioned Testing Farm or 1minutetip machine for debugging. Finally, it investigates the code in the provisioned environment to find the root cause.  
* **Output:** An updated DEV investigation sub-ticket with root cause analysis, customer impact, and a clear action plan.

**2\. The Fix Agent**

* **Role:** Prepares the fix by leveraging an existing upstream solution or implementing a new one following the "Upstream-First" policy, while strictly adhering to embargo protocols.  
* **Knowledge:** Component-specific coding standards, unit testing frameworks, documentation styles, and CVE/Embargo handling rules.  
* **Tools & Collaborators:** Git, GitHub/GitLab API, Code Gen LLM, and the \[QE\] Test Architect Agent.  
* **Workflow:** Checks the upstream repository first to see if the root cause has already been fixed. If a fix exists, it collects relevant commits and cleanly cherry-picks/backports them. If writing a fix, it generates a focused code patch, writes unit tests for that specific code module, and updates documentation. It calls the \[QE\] Test Architect Agent to share the root cause and patch details so QE can begin preparing End-to-End (E2E) tests in parallel. It also evaluates Jira metadata for CVE or embargo flags. For normal issues, it opens the upstream PR/MR and monitors upstream CI. For CVE/Embargoed issues, it keeps the prepared patch and tests strictly local/private without opening a public upstream PR.  
* **Output:** A cleanly cherry-picked patch, a new public upstream PR (for normal issues), or a private local patch (for CVEs), along with unit test coverage and a triggered E2E test design. It also updates the DEV investigation ticket with a link to the upstream PR if available.

**3\. The Downstream Packaging & MR Agent**

* **Role:** Prepares the downstream RPM package, verifies local builds, and opens the MR.  
* **Knowledge:** Branch models (Rawhide, Stream, z-stream), packaging tools (fedpkg, centpkg, rhpkg), and RPM .spec file structures.  
* **Tools & Collaborators:** Packager tools (mockbuild, scratch-build), and the GitLab API.  
* **Workflow:** Determines the correct tool/repo (e.g., centpkg for CentOS Stream). Generates patches, updates the .spec file, and updates the changelog. Runs a local mockbuild to ensure the spec file is valid. Enforces gating and opens the MR by formatting the commit message with Resolves: RHEL-xxxxx and opening the MR in GitLab. This triggers the RoG CI pipeline to create the standard package build.  
* **Output:** An open GitLab MR and a link to the MR in the MR preparation sub-ticket.

  ### 

  ### **Agentic Workflow for QE**

**1\. The Triage & Context Agent**

* **Role:** Analyzes the "What" and "Why".  
* **Knowledge:** Jira bug description and possible logs in the Jira issue.  
* **Tools & Collaborators:** Jira API and access to test repositories.  
* **Output:** A Root Cause Summary containing high-level technical analysis, as well as Reproduction Requirements detailing the architecture, OS version, and specific packages needed.

**2\. The Provisioning Agent**

* **Role:** Sets up the "Where".  
* **Knowledge:** Infrastructure availability and OS flavors.  
* **Tools & Collaborators:** 1minutetip and TestingFarm.  
* **Output:** Environment Info containing the IP address, SSH credentials, and OS state.

**3\. The Test Architect Agent**

* **Role:** Designs the "How".  
* **Knowledge:** Internal Git Repositories, including their structure, patterns, and style.  
* **Tools & Collaborators:** Git and an LLM with RAG (Retrieval-Augmented Generation) to search for existing tmt test patterns.  
* **Workflow:** Scans the repository for similar components. Generates a tmt test plan if needed (.fmf) alongside test scripts written in Python, Bash, or Beakerlib.  
* **Output:** A new test branch/commit that is ready for execution.

**4\. The Execution & Validation Agent**

* **Role:** Performs the "Action" and "Check".  
* **Knowledge:** Build installation and test execution flow.  
* **Tools & Collaborators:** tmt run, SSH, and the Jira API.  
* **Workflow:** Fetches and downloads the build attached to the Jira ticket. Deploys and installs the build on the provisioned machine. Runs the tmt test generated by the Architect. Finally, it reports and pushes the results as a comment to Jira.

**5\. NEWA Execution Agent**

* **Role:** Performs the execution of NEWA.  
* **Knowledge:** Deep knowledge of NEWA.  
* **Tools & Collaborators:** NEWA tool.  
* **Workflow:** Runs the NEWA execution.

  ---

  ### **The Unified DEV/QE Shared Agent Architecture**

When visualized as a single, collaborative AI team, the workflow operates as a seamless loop of parallel tasks and automated hand-offs between the DEV and QE agents:

1. **Investigation & Reproduction (In Parallel):** The \[DEV\] Investigation Agent assesses customer impact, read logs and determines the root cause. Simultaneously, the \[QE\] Triage Agent analyzes the issue logs to determine the "What and Why". For the hand-off, the DEV agent directly asks the \[QE\] Provisioning Agent to spin up an environment matching the customer's exact OS and architecture so it can debug immediately.  
2. **Code & Test Development (In Parallel):** The \[DEV\] Fix Agent writes the code patch, prepares the unit tests, or cherry-picks the upstream fix. For the hand-off, it instantly shares the root cause context and patch details with the \[QE\] Test Architect Agent. This allows the QE agent to design and generate the End-to-End (.fmf) test scenarios in parallel while the downstream code is being prepared.  
3. **Packaging & MR Creation:** The \[DEV\] Downstream Packaging & MR Agent takes over to prepare the .spec file, enforce gating rules by formatting the commit message with Resolves: RHEL-xxxxx, and open the GitLab MR. This automatically triggers the RoG CI pipeline to create the official build.  
4. **Preliminary Testing & Gating:** As soon as the CI build is ready on the MR, the \[QE\] Execution Agent steps in. It downloads the build, deploys it to a provisioned machine, and executes the End-to-End test plan generated in Step 2\. It then automatically pushes the results directly to Jira, effectively passing the Preliminary Testing gate.  
5. **Verification & Advisory Testing:** After the MR merges and the build promotes, the \[QE\] Validation Agent checks the build against the official composes, utilizing an MCP server plugin to quickly search and verify that the build successfully landed in the current available compose. Finally, the \[QE\] NEWA Agent executes the Errata process. It works through the mandated EW Checklist subtasks, such as SPEC file changes review and Erratum filelist review, and pushes the fully tested fix to the CDN staging environment.  
 


### DIAGRAMS

### SOURCES

[Identify agentic workflow for business critical activities](https://docs.google.com/document/d/1Xf8V5SqrbBzEbXEZyOZOtLAFK_gWt7lSWZPbL-ZrKhE/edit?usp=sharing)

[\[Specials\] Agentic SDLC: 3-Month Experimental Pilot Plan](https://docs.google.com/document/d/1oxmQve3wDMy9NjyZYq5rDhu1YpLkqWtT0iPuccr0HLM/edit?usp=sharing)

[Jotnar Ymir agents v2](https://docs.google.com/document/d/1zKeJQtIlGkgQ7QoEVFxz4dLVEjqB74_E3tW0_wCo6YM/edit?tab=t.ldxtls3phe81#heading=h.lavey9o6j3en)

[DEV/QE Merge – Baseline of Business-Critical Activities](https://docs.google.com/document/d/1Ho-fwoPZ9nBMCij8BQ-cEdsIin9Qc5iYUT-pIggn5hI/edit?tab=t.0)

