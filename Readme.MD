# MDADM state monitoring with Zabbix

## Host configuration

Create zabbix discovery script:

Copy the script from project `scripts/mdadm_discovery.sh` to destination server `/etc/zabbix/scripts`

Make sure to set execute permissions:

```bash
chmod +x /etc/zabbix/scripts/mdadm_discovery.sh
chown zabbix:zabbix /etc/zabbix/scripts/mdadm_discovery.sh
```

Edid Zabbix config file

```bash
# zabbiz agent2
vim /etc/zabbix/zabbix_agent2.conf
# zabbix agent
vim /etc/zabbix/zabbix_agentd.conf
```

Add content at the ent of this file:

```bash
# Enable System run for mdadm
AllowKey=system.run[mdadm.*]

# MDADM RAID monitoring UserParameters
UserParameter=mdadm.discovery,/etc/zabbix/scripts/mdadm_discovery.sh
№ UserParameter=mdadm.status[*],cat /proc/mdstat | grep ^$1 | grep -c "U"
UserParameter=mdadm.status[*],/usr/local/bin/check_mdadm.sh $1
UserParameter=mdadm.health[*],grep -c "active\|clean\|active_idle\|write_pending" /sys/block/$1/md/array_state
UserParameter=mdadm.degraded[*],cat /sys/block/$1/md/degraded
UserParameter=mdadm.sync_status[*],cat /proc/mdstat | grep -A2 ^$1 | grep -c "recovery\|resync"
```

For older Zabbix versions:

```bash
Instead of:
# Enable System run for mdadm
AllowKey=system.run[mdadm.*]

# Enable UserParameter for custom commands
EnableRemoteCommands=1
UnsafeUserParameters=1
```

restart zabbix agent

```bash
systemctl restart zabbix-agent2
```

Test configuration:

```bash
# zabbix agent
zabbix_agentd -t <key>
# zabbix agent 2
zabbix_agent2 -t <key>
# samples:
zabbix_agent2 -t mdadm.status[md0]
zabbix_agent2 -t mdadm.health[md0]
zabbix_agent2 -t mdadm.degraded[md0]
zabbix_agent2 -t mdadm.sync_status[md0]
```

### RAID Status

1. Create script `/usr/local/bin/check_mdadm.sh` 

Copy from `scripts/check_mdadm.sh` or `scripts/check_mdadm_log.sh` if you want to have extended logging

Make it executable:

```bash
chmod +x /usr/local/bin/check_mdadm.sh
```

2. Add UserParameter to zabbix_agentd.conf

```bash
UserParameter=mdadm.status[*],/usr/local/bin/check_mdadm.sh $1
```

#### Example Behavior

Given /proc/mdstat like:

##### Healthy RAID1

```bash
md0 : active raid1 sdb1[0] sdc1[1]
      976630336 blocks [2/2] [UU]
```

→ Script returns 0

##### Degraded RAID1

```bash
md0 : active raid1 sdb1[0] sdc1[1](F)
      976630336 blocks [2/1] [U_]
```

→ Script returns 1

##### Resync in progress

```bash
md0 : active raid1 sdb1[0] sdc1[1]
      976630336 blocks [2/1] [U_]
      [>....................]  recovery =  0.5%
```

→ Script returns 2

##### Wrong device (not found in /proc/mdstat)

→ Script returns 1 (problem)


#### ✅ Example log snippet:

```bash
===== 2025-08-30 13:10:22 Device: md0 - RESYNC/RECOVERY =====
Personalities : [raid1] 
md0 : active raid1 sdb1[0] sdc1[1]
      976630336 blocks [2/1] [U_]
      [>....................]  recovery =  0.5% (123456/976630336) finish=120.3min speed=13456K/sec

unused devices: <none>
----------------------------------------
```

### Create Logrotate config

##### Step 1. Create a logrotate config

Make a new file `/etc/logrotate.d/mdadm_status`:

```bash
/var/log/mdadm_status.log {
    weekly
    rotate 4
    compress
    missingok
    notifempty
    create 640 root adm
}
```

Explanation:

weekly → rotate once per week

rotate 4 → keep 4 old logs (so ~1 month history)

compress → gzip old logs to save space

missingok → don’t complain if file missing

notifempty → don’t rotate empty file

create 640 root adm → after rotation, create a fresh file with proper permissions

##### Step 2. Test logrotate

Run manually:

```bash
logrotate -f /etc/logrotate.d/mdadm_status
```

Then check:

```bash
ls -lh /var/log/mdadm_status.log*
```
