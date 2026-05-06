# Flight School Salesforce / MCAE — Metadata Repository

**Client:** Oliver Calhoun's Flight Training School  
**Prepared by:** Pivotal Leap  
**API Version:** 59.0  

---

## Project Structure

```
force-app/main/default/
├── objects/
│   ├── Lead/fields/                    # Custom fields on standard Lead object
│   ├── Campus__c/                      # Campus custom object + fields
│   ├── Program__c/                     # Program custom object + fields
│   ├── Application__c/                 # Application custom object + fields
│   ├── Certification_Milestone__c/     # FAA certification milestones
│   └── Compliance_Record__c/          # FAA compliance documents
├── customMetadata/                     # Compliance retention settings
└── profiles/                          # Profile definitions
```

## Deployment Order

Deploy in this order to respect object dependencies:

1. `Campus__c` — no dependencies
2. `Program__c` — depends on Campus__c
3. Lead custom fields — no object dependencies
4. `Application__c` — depends on Contact + Program__c
5. `Certification_Milestone__c` — depends on Contact
6. `Compliance_Record__c` — depends on Contact

## Deploy Commands

```bash
# Authenticate to org
sf org login web --alias FlightSchoolDev

# Deploy all metadata
sf project deploy start --source-dir force-app --target-org FlightSchoolDev

# Deploy single object
sf project deploy start --source-dir force-app/main/default/objects/Campus__c --target-org FlightSchoolDev

# Check deploy status
sf project deploy report
```

## Native Items — Manual Steps After Deploy

The following CANNOT be deployed via metadata and must be configured manually in each org:

- ⚠️ **Field History Tracking** on Compliance_Record__c (Status, Reviewed By, Approved By, Approved Date)
- ⚠️ **Salesforce Files** — enable on Compliance_Record__c object
- ⚠️ **Reports & Dashboards** — must be built manually per org
- ⚠️ **List Views** — must be created manually per org
- ⚠️ **Approval Process activation** — deploys inactive, must be activated per org
- ⚠️ **Scheduled Flow activation** — must be set per org after deploy
- ⚠️ **Web-to-Lead form HTML** — regenerate per org, update landing page embed codes
- ⚠️ **Business Hours** — org-specific data, create manually per org
- ⚠️ **Queue membership** — org-specific, assign users to queues per org
- ⚠️ **Campaign records** — data not metadata, import via Data Loader per org

## DevOps Pipeline

```
Dev Sandbox → QA Sandbox → UAT Sandbox → Production
```

See Implementation Task & Time Estimate workbook for deployment time budgets per hop.
