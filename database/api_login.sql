CREATE TABLE IF NOT EXISTS `ORGANIZATION` (
	`id_organization` CHAR(36) NOT NULL,
	`name_organization` VARCHAR(255) NOT NULL,
	`status` VARCHAR(255) NOT NULL COMMENT 'enum()',
	`legal_name` VARCHAR(255) NOT NULL,
	`document` VARCHAR(255) NOT NULL,
	`created_at` DATETIME NOT NULL,
	`updated_at` DATETIME NOT NULL,
	`deleted_at` DATETIME NOT NULL,
	PRIMARY KEY(`id_organization`)
);


CREATE TABLE IF NOT EXISTS `USER_ORGANIZATION` (
	`id_user_organization` CHAR(36) NOT NULL,
	`id_user` CHAR(36) UNIQUE COMMENT 'fk(USERS(id))',
	`id_organization` CHAR(36) UNIQUE COMMENT 'fk(ORGANIZATION(id))',
	`status` VARCHAR(255) COMMENT 'enum()',
	`role_id` INTEGER COMMENT 'fk(ROLES(id_role))',
	`created_at` DATETIME,
	`update_at` DATETIME,
	PRIMARY KEY(`id_user_organization`)
);


CREATE TABLE IF NOT EXISTS `ROLES` (
	`id_role` CHAR(36) NOT NULL,
	`organization_id` CHAR(36) NOT NULL UNIQUE,
	`name` VARCHAR(255) NOT NULL UNIQUE,
	`description` TEXT(65535) NOT NULL,
	`is_system` BOOLEAN NOT NULL,
	`created_at` DATETIME NOT NULL,
	PRIMARY KEY(`id_role`)
);


CREATE TABLE IF NOT EXISTS `SESSIONS` (
	`id_session` CHAR(36) NOT NULL,
	`user_id` CHAR(36) NOT NULL,
	`organization_id` CHAR(36) NOT NULL,
	`ip` VARCHAR(255) NOT NULL,
	`user_agent` TEXT(65535) NOT NULL,
	`created_at` DATETIME NOT NULL,
	`last_seen_at` DATETIME,
	`expires_at` DATETIME,
	`revoked_at` DATETIME,
	PRIMARY KEY(`id_session`)
);


CREATE TABLE IF NOT EXISTS `PASSWORD_RESET` (
	`id_password_reset` CHAR(36) NOT NULL,
	`id_user` CHAR(36),
	`token_hash` VARCHAR(255) UNIQUE,
	`request_ip` VARCHAR(255),
	`created_at` DATETIME,
	`expired_at` DATETIME,
	`used_at` DATETIME,
	PRIMARY KEY(`id_password_reset`)
);


CREATE TABLE IF NOT EXISTS `API_KEYS` (
	`id_api` CHAR(36) NOT NULL,
	`organization_id` CHAR(36) NOT NULL CHECK(fk(organization(id_organization))),
	`created_by` VARCHAR(255) NOT NULL COMMENT 'fk(users(id))',
	`name` VARCHAR(255) NOT NULL,
	`prefix` TEXT(65535),
	`key_hash` VARCHAR(255) NOT NULL,
	`mode` ENUM('test', 'live') NOT NULL,
	`scopes` JSON NOT NULL,
	`last_used_it` DATETIME,
	`created_at` DATETIME NOT NULL,
	`expires_at` DATETIME,
	`revoked_at` DATETIME,
	PRIMARY KEY(`id_api`)
);


CREATE TABLE IF NOT EXISTS `AUDIT_LOGS` (
	`id_log` CHAR(36) NOT NULL,
	`id_organization` CHAR(36),
	`id_user` CHAR(36),
	`id_api_key` CHAR(36),
	`action` TEXT(65535),
	`entity_type` TEXT(65535),
	`ip` VARCHAR(255),
	`metadata` JSON,
	`created_at` DATETIME,
	PRIMARY KEY(`id_log`)
);


CREATE TABLE IF NOT EXISTS `USERS` (
	`id_user` CHAR(36) NOT NULL,
	`full_name` VARCHAR(255) NOT NULL,
	`email` VARCHAR(255) NOT NULL,
	`email_verified_at` TIMESTAMP NOT NULL,
	`password_hash` VARCHAR(255) NOT NULL,
	`date_birth` DATE NOT NULL,
	`status` VARCHAR(255) NOT NULL COMMENT 'enum
',
	`updated_at` DATETIME NOT NULL,
	`created_at` DATETIME NOT NULL,
	`deleted_at` DATETIME NOT NULL,
	PRIMARY KEY(`id_user`)
);


CREATE TABLE IF NOT EXISTS `PERMISSIONS` (
	`id_permission` CHAR(36) NOT NULL,
	`code` VARCHAR(255),
	`description` TEXT(65535),
	PRIMARY KEY(`id_permission`)
);


CREATE TABLE IF NOT EXISTS `ROLE_PERMISSIONS` (
	`id_role_permissions` VARCHAR(36) NOT NULL,
	`id_role` CHAR(36),
	`permission_id` CHAR(36),
	PRIMARY KEY(`id_role_permissions`)
);


CREATE TABLE IF NOT EXISTS `USER_CREDENTIAL_2FA` (
	`id` CHAR(36) NOT NULL,
	`user_id` CHAR(36) NOT NULL COMMENT 'fk(USERS(id_user))',
	`type` VARCHAR(255) NOT NULL,
	`secret_encrypted` VARCHAR(255) NOT NULL,
	`label` VARCHAR(255),
	`confimed_at` DATETIME,
	`last_used_at` DATETIME,
	`created_at` DATETIME NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `INVITATION` (
	`id_invitation` CHAR(36) NOT NULL,
	`id_organization` CHAR(36),
	`email` VARCHAR(255),
	`token_hash` TEXT(65535) UNIQUE,
	`status` ENUM('pending', 'accepted', 'expired', 'revoked'),
	`created_at` DATETIME NOT NULL,
	`expires_at` DATETIME NOT NULL,
	`accept_at ` DATETIME,
	PRIMARY KEY(`id_invitation`)
);


ALTER TABLE `USERS`
ADD FOREIGN KEY(`id_user`) REFERENCES `USER_ORGANIZATION`(`id_user`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `ORGANIZATION`
ADD FOREIGN KEY(`id_organization`) REFERENCES `USER_ORGANIZATION`(`id_organization`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `USERS`
ADD FOREIGN KEY(`id_user`) REFERENCES `USER_CREDENTIAL_2FA`(`user_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `ORGANIZATION`
ADD FOREIGN KEY(`id_organization`) REFERENCES `ROLES`(`organization_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `ROLES`
ADD FOREIGN KEY(`id_role`) REFERENCES `ROLE_PERMISSIONS`(`id_role`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `PERMISSIONS`
ADD FOREIGN KEY(`id_permission`) REFERENCES `ROLE_PERMISSIONS`(`permission_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `ORGANIZATION`
ADD FOREIGN KEY(`id_organization`) REFERENCES `INVITATION`(`id_organization`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `USERS`
ADD FOREIGN KEY(`id_user`) REFERENCES `SESSIONS`(`user_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `ORGANIZATION`
ADD FOREIGN KEY(`id_organization`) REFERENCES `SESSIONS`(`organization_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `USERS`
ADD FOREIGN KEY(`id_user`) REFERENCES `AUDIT_LOGS`(`id_user`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `ORGANIZATION`
ADD FOREIGN KEY(`id_organization`) REFERENCES `AUDIT_LOGS`(`id_organization`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `USERS`
ADD FOREIGN KEY(`id_user`) REFERENCES `PASSWORD_RESET`(`id_user`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `ORGANIZATION`
ADD FOREIGN KEY(`id_organization`) REFERENCES `API_KEYS`(`organization_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;