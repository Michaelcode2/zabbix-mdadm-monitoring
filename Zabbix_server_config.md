## Zabbix Server Configuration

Set up the template and triggers on your Zabbix server:

    Go to Configuration → Templates
    Click "Create template"
    Fill in the basic template information:
        Name: Template MDADM RAID Monitoring
        Groups: Templates/Storage
    Add Discovery Rule:
        Name: MDADM RAID Discovery
        Type: Zabbix Agent
        Key: mdadm.discovery
        Update interval: 1h
    Add Item Prototypes to the discovery rule:
        RAID Status for {#MDNAME}
            Key: mdadm.status[{#MDNAME}]
            Type: Numeric (unsigned)
            Update interval: 5m
        RAID Health for {#MDNAME}
            Key: mdadm.health[{#MDNAME}]
            Type: Numeric (unsigned)
            Update interval: 5m
        RAID Degraded State for {#MDNAME}
            Key: mdadm.degraded[{#MDNAME}]
            Type: Numeric (unsigned)
            Update interval: 5m
        RAID Sync Status for {#MDNAME}
            Key: mdadm.sync_status[{#MDNAME}]
            Type: Numeric (unsigned)
            Update interval: 5m
    Add Trigger Prototypes:
        RAID {#MDNAME} is degraded
            Expression: last(/MDADM RAID Monitoring/mdadm.degraded[{#MDNAME}])>0
            Severity: High
        RAID {#MDNAME} is not active
            Expression: last(/MDADM RAID Monitoring/mdadm.health[{#MDNAME}])=0
            Severity: High
        RAID {#MDNAME} sync in progress
            Expression: last(/MDADM RAID Monitoring/mdadm.sync_status[{#MDNAME}])>0
            Severity: Information
    Save the template and link it to the hosts with MDADM RAID arrays
