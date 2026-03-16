# 🛡️ Automated Backup & Disk Monitoring System

> A production-ready Bash automation project that schedules daily server backups and monitors real-time disk usage on AWS EC2 — designed to prevent data loss and avoid disk overflow incidents.

---

## 📌 Project Overview

Managing server data manually is error-prone and risky. This project solves that by fully automating the backup lifecycle and proactively alerting when disk usage crosses a critical threshold — all without any manual intervention.

It runs silently in the background via a **cron job**, logs every action for auditability, and is deployed on **AWS EC2** with IAM roles for secure, credential-free access.

---

## ✨ Key Features

- 🔄 **Automated Daily Backups** — Compresses and archives server data every night at 2:00 AM using `tar`
- 📊 **Real-Time Disk Monitoring** — Checks disk usage after every backup and logs a warning if usage exceeds 80%
- 🕐 **Cron-Based Scheduling** — Fully hands-free execution; no manual triggers needed
- 📝 **Centralized Logging** — All backup and monitoring events are timestamped and written to a log file
- ☁️ **AWS EC2 Deployment** — Runs on a cloud Linux instance with IAM role-based access (no hardcoded credentials)
- 🔒 **Secure by Design** — Uses IAM Roles, Security Groups, and NACLs for layered AWS security

---

## 🏗️ Architecture & AWS Setup

```
┌─────────────────────────────────────────────────────┐
│                    AWS EC2 Instance                  │
│                                                      │
│  /home/ec2-user/data/        ← Source Directory      │
│  /home/ec2-user/backup/      ← Backup Destination    │
│  /home/ec2-user/backup.log   ← Log File              │
│                                                      │
│  Cron Job (0 2 * * *)        ← Runs at 2 AM daily    │
│       │                                              │
│       └──► backup_monitor.sh                         │
│               ├── Validates source directory         │
│               ├── Creates compressed .tar.gz backup  │
│               └── Checks disk usage → Logs result    │
└─────────────────────────────────────────────────────┘
```

| AWS Component     | Role in This Project                                      |
|-------------------|-----------------------------------------------------------|
| **EC2 Instance**  | Hosts and runs the backup automation script               |
| **IAM Role**      | Grants temporary, credential-free AWS resource access     |
| **Security Group**| Acts as an instance-level firewall for traffic control    |
| **NACL**          | Provides subnet-level network traffic filtering           |

---

## 📁 Project Structure

```
Automated-Backup-Monitoring/
│
├── backup_monitor.sh       # Core script: backup + disk monitoring logic
├── backup.log              # Auto-generated log file (created at runtime)
└── README.md               # Project documentation
```

---

## 🔍 How It Works

### Step 1 — Source Validation
Before doing anything, the script checks whether the source directory exists. If not, it logs an error and exits cleanly — no corrupt or empty backups.

```bash
if [ ! -d "$BACKUP_SRC" ]; then
  echo "ERROR: Source directory does not exist: $BACKUP_SRC" >> $LOGFILE
  exit 1
fi
```

### Step 2 — Compressed Backup
Creates a `.tar.gz` archive of the data directory, stamped with the current date for easy identification and retention management.

```bash
tar -czf $BACKUP_DEST/data_$(date +%F).tar.gz $BACKUP_SRC
# Output example: data_2025-03-16.tar.gz
```

### Step 3 — Disk Usage Monitoring
After the backup, the script checks the current disk usage percentage. If it exceeds **80%**, a warning is written to the log file.

```bash
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
if [ $DISK_USAGE -gt 80 ]; then
  echo "WARNING: Disk usage is above 80% on $(date)" >> $LOGFILE
else
  echo "Disk usage is normal on $(date)" >> $LOGFILE
fi
```

### Step 4 — Cron Automation
The script is scheduled to run automatically every night at 2:00 AM using a cron job.

```bash
0 2 * * * /home/ec2-user/backup_monitor.sh
```

---

## 🚀 Getting Started

### Prerequisites
- AWS EC2 instance running Amazon Linux / Ubuntu
- IAM Role attached to the EC2 instance with necessary permissions
- Bash shell (pre-installed on all Linux systems)

### Setup & Deployment

**1. Clone the repository**
```bash
git clone https://github.com/Muskaan-Tandel-824/Automated-Backup-Monitoring.git
cd Automated-Backup-Monitoring
```

**2. Make the script executable**
```bash
chmod +x backup_monitor.sh
```

**3. Configure your paths** (edit the variables at the top of the script)
```bash
BACKUP_SRC="/home/ec2-user/data"       # Directory to back up
BACKUP_DEST="/home/ec2-user/backup"    # Where backups are stored
LOGFILE="/home/ec2-user/backup/backup.log"
```

**4. Schedule with Cron**
```bash
crontab -e
# Add this line:
0 2 * * * /home/ec2-user/backup_monitor.sh
```

**5. Verify it's running**
```bash
tail -f /home/ec2-user/backup/backup.log
```

---

## 📋 Sample Log Output

```
Disk usage is normal on Sun Mar 16 02:00:01 UTC 2025
WARNING: Disk usage is above 80% on Mon Mar 17 02:00:01 UTC 2025
ERROR: Source directory does not exist: /home/ec2-user/data
```

---

## 🔐 Security Highlights

- **No hardcoded credentials** — IAM Roles provide temporary, automatically rotated access tokens
- **Instance-level protection** — Security Groups restrict inbound/outbound traffic to only what's needed
- **Subnet-level protection** — NACLs add an extra layer of network access control
- **Fail-safe design** — Script validates inputs before executing and exits on errors

---

## 🛠️ Tech Stack

| Technology | Purpose |
|------------|---------|
| **Bash**   | Core scripting language |
| **AWS EC2**| Cloud server hosting |
| **AWS IAM**| Secure role-based access management |
| **Cron**   | Job scheduling |
| **tar**    | File compression & archiving |
| **df / awk / sed** | Disk usage parsing |

---

## 🙋‍♀️ Author

**Muskaan Tandel**  
[![GitHub](https://img.shields.io/badge/GitHub-Muskaan--Tandel--824-181717?style=flat&logo=github)](https://github.com/Muskaan-Tandel-824)

---

## 📄 License

This project is open source and available under the [MIT License](LICENSE).
