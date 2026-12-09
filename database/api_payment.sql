CREATE TABLE IF NOT EXISTS `disputes` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`payment_id` CHAR(36) NOT NULL,
	`provider_dispute_id` VARCHAR(100) NOT NULL,
	`amount` BIGINT NOT NULL,
	`currency` CHAR(3) NOT NULL DEFAULT 'BRL',
	`reason_code` VARCHAR(30) NOT NULL,
	`reason` VARCHAR(255),
	`status` VARCHAR(20) NOT NULL DEFAULT 'open' COMMENT 'open | under_review | won | lost | accepted',
	`evidence` JSON,
	`evidence_due_at` TIMESTAMP,
	`opened_at` TIMESTAMP NOT NULL,
	`resolved_at` TIMESTAMP,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `refunds` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`payment_id` CHAR(36) NOT NULL,
	`amount` BIGINT NOT NULL,
	`currency` CHAR(3) NOT NULL DEFAULT 'BRL',
	`reason` VARCHAR(30) NOT NULL COMMENT 'requested_by_customer | duplicate | fraud | other',
	`status` VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT 'pending | succeeded | failed',
	`provider_refund_id` VARCHAR(100),
	`failure_message` VARCHAR(255),
	`created_by` VARCHAR(100),
	`processed_at` TIMESTAMP,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `payment_status_history` (
	`id` BIGINT NOT NULL AUTO_INCREMENT,
	`organization_id` CHAR(36) NOT NULL,
	`payment_id` CHAR(36) NOT NULL,
	`from_status` VARCHAR(30),
	`to_status` VARCHAR(30) NOT NULL,
	`reason` VARCHAR(255),
	`actor` VARCHAR(100) COMMENT 'system | user:id | webhook',
	`created_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `payment_attempts` (
	`id` CHAR(36) NOT NULL,
	`organization_id` CHAR(36) NOT NULL,
	`payment_id` CHAR(36) NOT NULL,
	`provider_id` CHAR(36) NOT NULL,
	`attempt_number` INTEGER NOT NULL,
	`status` VARCHAR(20) NOT NULL COMMENT 'approved | declined | error | timeout',
	`provider_transaction_id` VARCHAR(100),
	`authorization_code` VARCHAR(50),
	`response_code` VARCHAR(50),
	`response_message` VARCHAR(255),
	`raw_response` JSON,
	`latency_ms` INTEGER,
	`created_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `payments` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`customer_id` CHAR(36),
	`payment_method_id` CHAR(36),
	`provider_id` CHAR(36),
	`invoice_id` CHAR(36),
	`mode` VARCHAR(10) NOT NULL DEFAULT 'live' COMMENT 'test | live',
	`method_type` VARCHAR(20) NOT NULL COMMENT 'card | pix | boleto',
	`amount` BIGINT NOT NULL COMMENT 'em centavos',
	`currency` CHAR(3) NOT NULL DEFAULT 'BRL',
	`amount_refunded` BIGINT NOT NULL DEFAULT 0,
	`fee_amount` BIGINT NOT NULL DEFAULT 0,
	`net_amount` BIGINT NOT NULL DEFAULT 0,
	`installments` INTEGER NOT NULL DEFAULT 1,
	`capture_mode` VARCHAR(20) NOT NULL DEFAULT 'automatic' COMMENT 'automatic | manual',
	`status` VARCHAR(30) NOT NULL DEFAULT 'pending' COMMENT 'pending | authorized | paid | failed | canceled | refunded | partially_refunded | in_dispute',
	`description` VARCHAR(255),
	`statement_descriptor` VARCHAR(22),
	`provider_payment_id` VARCHAR(100),
	`failure_code` VARCHAR(50),
	`failure_message` VARCHAR(255),
	`idempotency_key` VARCHAR(100),
	`metadata` JSON,
	`authorized_at` TIMESTAMP,
	`paid_at` TIMESTAMP,
	`canceled_at` TIMESTAMP,
	`expires_at` TIMESTAMP,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE UNIQUE INDEX ``
ON `payments` (`organization_id`, `idempotency_key`);
CREATE INDEX ``
ON `payments` (`organization_id`, `created_at`);
CREATE INDEX ``
ON `payments` (`organization_id`, `status`);
CREATE INDEX ``
ON `payments` (`provider_id`, `provider_payment_id`);
CREATE TABLE IF NOT EXISTS `bank_accounts` (
	`id` CHAR(36) NOT NULL,
	`organization_id` CHAR(36) NOT NULL,
	`bank_code` VARCHAR(10) NOT NULL,
	`branch` VARCHAR(10) NOT NULL,
	`account_number` VARCHAR(20) NOT NULL,
	`account_digit` VARCHAR(2),
	`account_type` VARCHAR(20) NOT NULL COMMENT 'checking | savings',
	`holder_name` VARCHAR(255) NOT NULL,
	`holder_document` VARCHAR(20) NOT NULL,
	`pix_key` VARCHAR(140),
	`pix_key_type` VARCHAR(20),
	`status` VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT 'pending | verified | rejected | removed',
	`is_default` BOOLEAN NOT NULL DEFAULT false,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `payment_methods` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`customer_id` CHAR(36),
	`provider_id` CHAR(36) NOT NULL,
	`type` VARCHAR(20) NOT NULL COMMENT 'card | pix | boleto | bank_account',
	`provider_token` VARCHAR(255) NOT NULL COMMENT 'token do adquirente, nunca o numero do cartao',
	`card_brand` VARCHAR(20),
	`card_last4` CHAR(4),
	`card_exp_month` SMALLINT,
	`card_exp_year` SMALLINT,
	`card_holder_name` VARCHAR(120),
	`fingerprint` VARCHAR(64),
	`status` VARCHAR(20) NOT NULL DEFAULT 'active' COMMENT 'active | expired | removed',
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `customers` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`external_id` VARCHAR(100),
	`name` VARCHAR(255) NOT NULL,
	`email` VARCHAR(255),
	`phone` VARCHAR(30),
	`document_type` VARCHAR(10) COMMENT 'cpf | cnpj',
	`document` VARCHAR(20),
	`address` JSON,
	`metadata` JSON,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	`deleted_at` TIMESTAMP,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `payout_items` (
	`id` CHAR(36) NOT NULL,
	`payout_id` CHAR(36) NOT NULL,
	`payment_id` CHAR(36),
	`refund_id` CHAR(36),
	`dispute_id` CHAR(36),
	`amount` BIGINT NOT NULL COMMENT 'positivo para entradas, negativo para estornos e disputas',
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `payouts` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`bank_account_id` CHAR(36) NOT NULL,
	`mode` VARCHAR(10) NOT NULL DEFAULT 'live' COMMENT 'test | live',
	`amount` BIGINT NOT NULL COMMENT 'em centavos',
	`currency` CHAR(3) NOT NULL DEFAULT 'BRL',
	`status` VARCHAR(20) NOT NULL DEFAULT 'scheduled' COMMENT 'scheduled | processing | paid | failed | canceled',
	`method` VARCHAR(10) NOT NULL COMMENT 'pix | ted',
	`scheduled_for` DATE NOT NULL,
	`provider_payout_id` VARCHAR(100),
	`failure_message` VARCHAR(255),
	`paid_at` TIMESTAMP,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


ALTER TABLE `payment_methods`
ADD FOREIGN KEY(`customer_id`) REFERENCES `customers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payments`
ADD FOREIGN KEY(`customer_id`) REFERENCES `customers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payments`
ADD FOREIGN KEY(`payment_method_id`) REFERENCES `payment_methods`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payment_attempts`
ADD FOREIGN KEY(`payment_id`) REFERENCES `payments`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payment_status_history`
ADD FOREIGN KEY(`payment_id`) REFERENCES `payments`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `refunds`
ADD FOREIGN KEY(`payment_id`) REFERENCES `payments`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `disputes`
ADD FOREIGN KEY(`payment_id`) REFERENCES `payments`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payouts`
ADD FOREIGN KEY(`bank_account_id`) REFERENCES `bank_accounts`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payout_items`
ADD FOREIGN KEY(`payout_id`) REFERENCES `payouts`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payout_items`
ADD FOREIGN KEY(`payment_id`) REFERENCES `payments`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payout_items`
ADD FOREIGN KEY(`refund_id`) REFERENCES `refunds`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payout_items`
ADD FOREIGN KEY(`dispute_id`) REFERENCES `disputes`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;