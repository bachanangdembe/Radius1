-- FreeRADIUS SQL Schema for RadiusManager
-- Run on Ubuntu: mysql -u root -p radius < radius.sql

-- radacct: Accounting records
DROP TABLE IF EXISTS radacct;
CREATE TABLE radacct (
    radacctid        BIGINT AUTO_INCREMENT PRIMARY KEY,
    acctsessionid    VARCHAR(64) DEFAULT NULL,
    acctuniqueid     VARCHAR(32) DEFAULT NULL UNIQUE,
    username         VARCHAR(64) DEFAULT NULL,
    groupname        VARCHAR(64) DEFAULT NULL,
    realm            VARCHAR(64) DEFAULT NULL,
    nasipaddress     VARCHAR(45) DEFAULT NULL,
    nasportid        VARCHAR(32) DEFAULT NULL,
    nasporttype      VARCHAR(32) DEFAULT NULL,
    acctstarttime    DATETIME DEFAULT NULL,
    acctupdatetime   DATETIME DEFAULT NULL,
    acctstoptime     DATETIME DEFAULT NULL,
    acctinterval     INT DEFAULT NULL,
    acctsessiontime  INT UNSIGNED DEFAULT NULL,
    acctauthentic    VARCHAR(32) DEFAULT NULL,
    connectinfo_start VARCHAR(128) DEFAULT NULL,
    connectinfo_stop  VARCHAR(128) DEFAULT NULL,
    acctinputoctets  BIGINT DEFAULT 0,
    acctoutputoctets BIGINT DEFAULT 0,
    calledstationid  VARCHAR(64) DEFAULT NULL,
    callingstationid VARCHAR(64) DEFAULT NULL,
    acctterminatecause VARCHAR(32) DEFAULT NULL,
    servicetype      VARCHAR(32) DEFAULT NULL,
    framedprotocol   VARCHAR(32) DEFAULT NULL,
    framedipaddress  VARCHAR(45) DEFAULT NULL,
    acctstartdelay   INT UNSIGNED DEFAULT NULL,
    acctstopdelay    INT UNSIGNED DEFAULT NULL,
    INDEX username (username),
    INDEX nasipaddress (nasipaddress),
    INDEX acctstarttime (acctstarttime),
    INDEX acctstoptime (acctstoptime),
    INDEX callingstationid (callingstationid),
    INDEX framedipaddress (framedipaddress)
) ENGINE=InnoDB;

-- radcheck: Check items for authentication/authorization
DROP TABLE IF EXISTS radcheck;
CREATE TABLE radcheck (
    id        BIGINT AUTO_INCREMENT PRIMARY KEY,
    username  VARCHAR(64) DEFAULT NULL,
    attribute VARCHAR(64) DEFAULT NULL,
    op        VARCHAR(2) DEFAULT ':=',
    value     VARCHAR(253) DEFAULT NULL,
    INDEX username (username)
) ENGINE=InnoDB;

-- radreply: Reply items
DROP TABLE IF EXISTS radreply;
CREATE TABLE radreply (
    id        BIGINT AUTO_INCREMENT PRIMARY KEY,
    username  VARCHAR(64) DEFAULT NULL,
    attribute VARCHAR(64) DEFAULT NULL,
    op        VARCHAR(2) DEFAULT ':=',
    value     VARCHAR(253) DEFAULT NULL,
    INDEX username (username)
) ENGINE=InnoDB;

-- radgroupcheck: Group check items
DROP TABLE IF EXISTS radgroupcheck;
CREATE TABLE radgroupcheck (
    id        BIGINT AUTO_INCREMENT PRIMARY KEY,
    groupname VARCHAR(64) DEFAULT NULL,
    attribute VARCHAR(64) DEFAULT NULL,
    op        VARCHAR(2) DEFAULT ':=',
    value     VARCHAR(253) DEFAULT NULL,
    INDEX groupname (groupname)
) ENGINE=InnoDB;

-- radgroupreply: Group reply items
DROP TABLE IF EXISTS radgroupreply;
CREATE TABLE radgroupreply (
    id        BIGINT AUTO_INCREMENT PRIMARY KEY,
    groupname VARCHAR(64) DEFAULT NULL,
    attribute VARCHAR(64) DEFAULT NULL,
    op        VARCHAR(2) DEFAULT ':=',
    value     VARCHAR(253) DEFAULT NULL,
    INDEX groupname (groupname)
) ENGINE=InnoDB;

-- radusergroup: User-group mapping
DROP TABLE IF EXISTS radusergroup;
CREATE TABLE radusergroup (
    id        BIGINT AUTO_INCREMENT PRIMARY KEY,
    username  VARCHAR(64) DEFAULT NULL,
    groupname VARCHAR(64) DEFAULT NULL,
    priority  INT DEFAULT 0,
    INDEX username (username)
) ENGINE=InnoDB;

-- nas: NAS / client devices
DROP TABLE IF EXISTS nas;
CREATE TABLE nas (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    nasname     VARCHAR(128) DEFAULT NULL,
    shortname   VARCHAR(32) DEFAULT NULL,
    type        VARCHAR(30) DEFAULT 'other',
    ports       INT DEFAULT NULL,
    secret      VARCHAR(60) DEFAULT NULL,
    server      VARCHAR(64) DEFAULT NULL,
    community   VARCHAR(64) DEFAULT NULL,
    description VARCHAR(200) DEFAULT NULL
) ENGINE=InnoDB;

-- rm_postauth: Post-authentication log (custom table)
DROP TABLE IF EXISTS rm_postauth;
CREATE TABLE rm_postauth (
    id               BIGINT AUTO_INCREMENT PRIMARY KEY,
    username         VARCHAR(64) DEFAULT NULL,
    pass             VARCHAR(64) DEFAULT NULL,
    reply            VARCHAR(32) DEFAULT NULL,
    nasipaddress     VARCHAR(45) DEFAULT NULL,
    authdate         DATETIME DEFAULT NULL,
    calledstationid  VARCHAR(64) DEFAULT NULL,
    callingstationid VARCHAR(64) DEFAULT NULL,
    INDEX username (username)
) ENGINE=InnoDB;

-- rm_ippools: IP pool ranges (RADIUS pool configuration)
DROP TABLE IF EXISTS rm_ippools;
CREATE TABLE rm_ippools (
    poolname    VARCHAR(32) PRIMARY KEY,
    first_ip    VARCHAR(45) DEFAULT NULL,
    last_ip     VARCHAR(45) DEFAULT NULL,
    next_pool   VARCHAR(32) DEFAULT NULL,
    description VARCHAR(255) DEFAULT NULL,
    type        VARCHAR(16) DEFAULT 'RADIUS',
    created_at  TIMESTAMP NULL DEFAULT NULL,
    updated_at  TIMESTAMP NULL DEFAULT NULL
) ENGINE=InnoDB;

-- Grant permissions
GRANT SELECT ON radius.radcheck TO 'radius'@'localhost';
GRANT SELECT ON radius.radreply TO 'radius'@'localhost';
GRANT SELECT ON radius.radusergroup TO 'radius'@'localhost';
GRANT SELECT ON radius.radgroupcheck TO 'radius'@'localhost';
GRANT SELECT ON radius.radgroupreply TO 'radius'@'localhost';
GRANT SELECT ON radius.nas TO 'radius'@'localhost';
GRANT SELECT, INSERT, UPDATE ON radius.radacct TO 'radius'@'localhost';
GRANT SELECT, INSERT ON radius.rm_postauth TO 'radius'@'localhost';
GRANT SELECT ON radius.rm_ippools TO 'radius'@'localhost';
FLUSH PRIVILEGES;
