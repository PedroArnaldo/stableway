CREATE TABLE IF NOT EXISTS `settlement_items` (
	`id` CHAR(36) NOT NULL,
	`settlement_id` CHAR(36) NOT NULL,
	`payment_id` CHAR(36),
	`conversion_id` CHAR(36),
	`provider_transaction_id` VARCHAR(100) NOT NULL,
	`amount` BIGINT NOT NULL,
	`status` VARCHAR(20) NOT NULL DEFAULT 'matched' COMMENT 'matched | missing | divergent',
	`note` VARCHAR(255),
	`created_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE INDEX `idx_settlement_items_settlement`
ON `settlement_items` (`settlement_id`);
CREATE INDEX `idx_settlement_items_provider_tx`
ON `settlement_items` (`provider_transaction_id`);
CREATE TABLE IF NOT EXISTS `settlements` (
	`id` CHAR(36) NOT NULL,
	`provider_id` CHAR(36) NOT NULL COMMENT 'PSP do Pix ou corretora',
	`asset_id` CHAR(36) NOT NULL,
	`reference_date` DATE NOT NULL,
	`file_name` VARCHAR(255),
	`file_hash` VARCHAR(64) COMMENT 'evita importar o mesmo arquivo duas vezes',
	`expected_amount` BIGINT NOT NULL,
	`received_amount` BIGINT NOT NULL,
	`difference` BIGINT NOT NULL DEFAULT 0 COMMENT 'received_amount - expected_amount',
	`status` VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT 'pending | matched | divergent',
	`reconciled_at` TIMESTAMP,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE INDEX `idx_settlements_provider_date`
ON `settlements` (`provider_id`, `reference_date`);
CREATE UNIQUE INDEX `ux_settlements_provider_file`
ON `settlements` (`provider_id`, `file_hash`);
CREATE TABLE IF NOT EXISTS `customer_kyc_verifications` (
	`id` CHAR(36) NOT NULL,
	`customer_id` CHAR(36) NOT NULL,
	`provider_id` CHAR(36),
	`provider_reference` VARCHAR(100),
	`status` VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT 'pending | in_review | approved | rejected',
	`level` INTEGER NOT NULL DEFAULT 0,
	`rejection_reason` VARCHAR(255),
	`reviewed_at` TIMESTAMP,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE INDEX `idx_kyc_customer`
ON `customer_kyc_verifications` (`customer_id`);
CREATE TABLE IF NOT EXISTS `assets` (
	`id` CHAR(36) NOT NULL,
	`code` VARCHAR(10) NOT NULL UNIQUE COMMENT 'BRL | USDC',
	`name` VARCHAR(60) NOT NULL,
	`type` VARCHAR(10) NOT NULL COMMENT 'fiat | crypto',
	`decimals` SMALLINT NOT NULL COMMENT 'BRL = 2, USDC = 6',
	`is_active` BOOLEAN NOT NULL DEFAULT true,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `disputes` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`payment_id` CHAR(36) NOT NULL,
	`type` VARCHAR(20) NOT NULL DEFAULT 'med' COMMENT 'med | other',
	`provider_dispute_id` VARCHAR(100),
	`amount` BIGINT NOT NULL,
	`currency` CHAR(3) NOT NULL DEFAULT 'BRL',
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
	`pix_e2e_id` VARCHAR(40),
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


CREATE INDEX `idx_payment_status_history_payment`
ON `payment_status_history` (`payment_id`);
CREATE TABLE IF NOT EXISTS `networks` (
	`id` CHAR(36) NOT NULL,
	`code` VARCHAR(30) NOT NULL UNIQUE COMMENT 'polygon | base | solana | ethereum',
	`name` VARCHAR(60) NOT NULL,
	`chain_id` INTEGER COMMENT 'nulo em redes nao EVM, como Solana',
	`required_confirmations` INTEGER NOT NULL DEFAULT 12,
	`explorer_url` VARCHAR(255),
	`is_active` BOOLEAN NOT NULL DEFAULT true,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `payments` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`customer_id` CHAR(36) NOT NULL,
	`quote_id` CHAR(36) NOT NULL,
	`provider_id` CHAR(36),
	`mode` VARCHAR(10) NOT NULL DEFAULT 'live' COMMENT 'test | live',
	`amount` BIGINT NOT NULL COMMENT 'BRL em centavos',
	`currency` CHAR(3) NOT NULL DEFAULT 'BRL',
	`amount_refunded` BIGINT NOT NULL DEFAULT 0,
	`fee_amount` BIGINT NOT NULL DEFAULT 0,
	`status` VARCHAR(30) NOT NULL DEFAULT 'pending' COMMENT 'pending | paid | expired | failed | refunded | partially_refunded | in_dispute',
	`pix_txid` VARCHAR(40),
	`pix_e2e_id` VARCHAR(40) COMMENT 'ID fim a fim da transacao Pix',
	`pix_qr_code` TEXT,
	`payer_name` VARCHAR(255),
	`payer_document` VARCHAR(20),
	`description` VARCHAR(255),
	`provider_payment_id` VARCHAR(100),
	`failure_code` VARCHAR(50),
	`failure_message` VARCHAR(255),
	`idempotency_key` VARCHAR(100),
	`metadata` JSON,
	`paid_at` TIMESTAMP,
	`expires_at` TIMESTAMP,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE UNIQUE INDEX `ux_payments_org_idempotency`
ON `payments` (`organization_id`, `idempotency_key`);
CREATE INDEX `idx_payments_org_created`
ON `payments` (`organization_id`, `created_at`);
CREATE INDEX `idx_payments_org_status`
ON `payments` (`organization_id`, `status`);
CREATE INDEX `idx_payments_pix_e2e`
ON `payments` (`pix_e2e_id`);
CREATE INDEX `idx_payments_provider_payment`
ON `payments` (`provider_id`, `provider_payment_id`);
CREATE TABLE IF NOT EXISTS `asset_networks` (
	`id` CHAR(36) NOT NULL,
	`asset_id` CHAR(36) NOT NULL,
	`network_id` CHAR(36) NOT NULL,
	`contract_address` VARCHAR(100) NOT NULL COMMENT 'contrato do USDC nessa rede',
	`decimals` SMALLINT NOT NULL COMMENT 'casas decimais do token nessa rede',
	`min_transfer_amount` BIGINT NOT NULL DEFAULT 0,
	`is_active` BOOLEAN NOT NULL DEFAULT true,
	PRIMARY KEY(`id`)
);


CREATE UNIQUE INDEX `ux_asset_networks_asset_network`
ON `asset_networks` (`asset_id`, `network_id`);
CREATE TABLE IF NOT EXISTS `wallets` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`customer_id` CHAR(36) NOT NULL,
	`network_id` CHAR(36) NOT NULL,
	`address` VARCHAR(100) NOT NULL,
	`label` VARCHAR(60),
	`type` VARCHAR(20) NOT NULL DEFAULT 'self_custody' COMMENT 'self_custody | exchange',
	`status` VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT 'pending | verified | blocked | removed',
	`is_default` BOOLEAN NOT NULL DEFAULT false,
	`verified_at` TIMESTAMP,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE UNIQUE INDEX `ux_wallets_customer_network_address`
ON `wallets` (`customer_id`, `network_id`, `address`);
CREATE INDEX `idx_wallets_address`
ON `wallets` (`address`);
CREATE TABLE IF NOT EXISTS `customers` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`external_id` VARCHAR(100) COMMENT 'ID do cliente no sistema da empresa',
	`full_name` VARCHAR(255) NOT NULL,
	`email` VARCHAR(255),
	`phone` VARCHAR(30),
	`document` VARCHAR(20) NOT NULL COMMENT 'CPF',
	`birth_date` DATE,
	`country` CHAR(2) NOT NULL DEFAULT 'BR',
	`address` JSON,
	`kyc_status` VARCHAR(20) NOT NULL DEFAULT 'not_started' COMMENT 'not_started | pending | approved | rejected',
	`kyc_level` INTEGER NOT NULL DEFAULT 0 COMMENT 'define o limite operacional',
	`is_pep` BOOLEAN NOT NULL DEFAULT false COMMENT 'pessoa politicamente exposta',
	`metadata` JSON,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	`deleted_at` TIMESTAMP,
	PRIMARY KEY(`id`)
);


CREATE UNIQUE INDEX `ux_customers_org_document`
ON `customers` (`organization_id`, `document`);
CREATE INDEX `idx_customers_org_external`
ON `customers` (`organization_id`, `external_id`);
CREATE TABLE IF NOT EXISTS `providers` (
	`id` CHAR(36) NOT NULL,
	`code` VARCHAR(30) NOT NULL UNIQUE COMMENT 'ex: pix_psp_x, exchange_y, custody_z',
	`name` VARCHAR(100) NOT NULL,
	`type` VARCHAR(20) NOT NULL COMMENT 'pix_psp | exchange | custody | kyc | screening',
	`is_active` BOOLEAN NOT NULL DEFAULT true,
	`priority` INTEGER NOT NULL DEFAULT 0 COMMENT 'ordem de roteamento',
	`config_ref` VARCHAR(255) COMMENT 'referencia ao cofre de segredos, nunca a credencial',
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `balances` (
	`id` CHAR(36) NOT NULL,
	`organization_id` CHAR(36) NOT NULL,
	`asset_id` CHAR(36) NOT NULL,
	`available` BIGINT NOT NULL DEFAULT 0,
	`pending` BIGINT NOT NULL DEFAULT 0,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE UNIQUE INDEX `ux_balances_org_asset`
ON `balances` (`organization_id`, `asset_id`);
CREATE TABLE IF NOT EXISTS `ledger_entries` (
	`id` BIGINT NOT NULL AUTO_INCREMENT,
	`transaction_id` CHAR(36) NOT NULL,
	`account_id` CHAR(36) NOT NULL,
	`asset_id` CHAR(36) NOT NULL,
	`direction` VARCHAR(6) NOT NULL COMMENT 'debit | credit',
	`amount` BIGINT NOT NULL COMMENT 'sempre positivo, na menor unidade do ativo',
	`created_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE INDEX `idx_ledger_entries_account_created`
ON `ledger_entries` (`account_id`, `created_at`);
CREATE INDEX `idx_ledger_entries_transaction`
ON `ledger_entries` (`transaction_id`);
CREATE TABLE IF NOT EXISTS `ledger_transactions` (
	`id` CHAR(36) NOT NULL,
	`organization_id` CHAR(36),
	`type` VARCHAR(30) NOT NULL COMMENT 'pix_in | conversion | transfer_out | fee | refund | adjustment',
	`reference_type` VARCHAR(30) NOT NULL,
	`reference_id` CHAR(36) NOT NULL,
	`description` VARCHAR(255),
	`idempotency_key` VARCHAR(100) NOT NULL UNIQUE,
	`posted_at` TIMESTAMP NOT NULL,
	`created_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE INDEX `idx_ledger_transactions_reference`
ON `ledger_transactions` (`reference_type`, `reference_id`);
CREATE TABLE IF NOT EXISTS `ledger_accounts` (
	`id` CHAR(36) NOT NULL,
	`organization_id` CHAR(36) COMMENT 'nulo = conta da plataforma',
	`asset_id` CHAR(36) NOT NULL,
	`code` VARCHAR(50) NOT NULL COMMENT 'ex: pix_receivable, brl_cash, usdc_inventory, fees_revenue',
	`type` VARCHAR(20) NOT NULL COMMENT 'asset | liability | revenue | expense',
	`created_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE UNIQUE INDEX `ux_ledger_accounts_org_code_asset`
ON `ledger_accounts` (`organization_id`, `code`, `asset_id`);
CREATE TABLE IF NOT EXISTS `crypto_transfers` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`customer_id` CHAR(36) NOT NULL,
	`conversion_id` CHAR(36) NOT NULL,
	`wallet_id` CHAR(36) NOT NULL,
	`asset_id` CHAR(36) NOT NULL,
	`network_id` CHAR(36) NOT NULL,
	`provider_id` CHAR(36) COMMENT 'custodia ou provedor que assina e envia',
	`amount` BIGINT NOT NULL COMMENT 'micro-USDC',
	`network_fee` BIGINT NOT NULL DEFAULT 0,
	`from_address` VARCHAR(100),
	`to_address` VARCHAR(100) NOT NULL,
	`status` VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT 'pending | screening | broadcasted | confirming | confirmed | failed | blocked',
	`tx_hash` VARCHAR(100),
	`block_number` BIGINT,
	`confirmations` INTEGER NOT NULL DEFAULT 0,
	`failure_message` VARCHAR(255),
	`broadcasted_at` TIMESTAMP,
	`confirmed_at` TIMESTAMP,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE UNIQUE INDEX `ux_crypto_transfers_network_hash`
ON `crypto_transfers` (`network_id`, `tx_hash`);
CREATE INDEX `idx_crypto_transfers_status_created`
ON `crypto_transfers` (`status`, `created_at`);
CREATE TABLE IF NOT EXISTS `conversions` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`customer_id` CHAR(36) NOT NULL,
	`payment_id` CHAR(36) NOT NULL,
	`quote_id` CHAR(36) NOT NULL,
	`provider_id` CHAR(36) COMMENT 'corretora usada',
	`from_asset_id` CHAR(36) NOT NULL,
	`to_asset_id` CHAR(36) NOT NULL,
	`from_amount` BIGINT NOT NULL COMMENT 'BRL em centavos',
	`to_amount` BIGINT NOT NULL COMMENT 'USDC em micro-USDC',
	`executed_rate` DECIMAL(20,8) COMMENT 'BRL por 1 USDC, na execucao real',
	`fee_amount` BIGINT NOT NULL DEFAULT 0,
	`status` VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT 'pending | executing | completed | failed',
	`provider_order_id` VARCHAR(100),
	`failure_message` VARCHAR(255),
	`executed_at` TIMESTAMP,
	`created_at` TIMESTAMP NOT NULL,
	`updated_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE TABLE IF NOT EXISTS `quotes` (
	`id` CHAR(36) NOT NULL,
	`public_id` VARCHAR(40) NOT NULL UNIQUE,
	`organization_id` CHAR(36) NOT NULL,
	`customer_id` CHAR(36) NOT NULL,
	`provider_id` CHAR(36) COMMENT 'API de cotacao usada',
	`provider_quote_id` VARCHAR(100) COMMENT 'ID da cotacao no provedor, quando for firme',
	`is_firm` BOOLEAN NOT NULL DEFAULT false COMMENT 'true = cotacao garantida pelo provedor; false = so preco de referencia',
	`from_asset_id` CHAR(36) NOT NULL,
	`to_asset_id` CHAR(36) NOT NULL,
	`network_id` CHAR(36) NOT NULL,
	`from_amount` BIGINT NOT NULL COMMENT 'BRL em centavos',
	`to_amount` BIGINT NOT NULL COMMENT 'USDC em micro-USDC, ja descontadas as taxas',
	`source_rate` DECIMAL(20,8) NOT NULL COMMENT 'taxa bruta da API, BRL por 1 USDC',
	`rate` DECIMAL(20,8) NOT NULL COMMENT 'taxa final ao cliente, com spread',
	`spread_bps` INTEGER NOT NULL DEFAULT 0,
	`fee_amount` BIGINT NOT NULL DEFAULT 0 COMMENT 'taxa da plataforma em centavos de BRL',
	`network_fee` BIGINT NOT NULL DEFAULT 0 COMMENT 'taxa de rede em micro-USDC',
	`source_fetched_at` TIMESTAMP NOT NULL COMMENT 'quando a API respondeu',
	`raw_response` JSON COMMENT 'resposta da API, sem dados sensiveis, para auditoria',
	`status` VARCHAR(20) NOT NULL DEFAULT 'active' COMMENT 'active | used | expired',
	`expires_at` TIMESTAMP NOT NULL,
	`created_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE INDEX `idx_quotes_status_expires`
ON `quotes` (`status`, `expires_at`);
CREATE INDEX `idx_quotes_customer`
ON `quotes` (`customer_id`);
CREATE TABLE IF NOT EXISTS `wallet_screenings` (
	`id` CHAR(36) NOT NULL,
	`wallet_id` CHAR(36) NOT NULL,
	`provider_id` CHAR(36),
	`result` VARCHAR(20) NOT NULL COMMENT 'approved | review | denied',
	`risk_score` DECIMAL(5,2),
	`reasons` JSON COMMENT 'sancoes, mixers, origem suspeita',
	`created_at` TIMESTAMP NOT NULL,
	PRIMARY KEY(`id`)
);


CREATE INDEX `idx_wallet_screenings_wallet`
ON `wallet_screenings` (`wallet_id`);
ALTER TABLE `customer_kyc_verifications`
ADD FOREIGN KEY(`customer_id`) REFERENCES `customers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `customer_kyc_verifications`
ADD FOREIGN KEY(`provider_id`) REFERENCES `providers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `asset_networks`
ADD FOREIGN KEY(`asset_id`) REFERENCES `assets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `asset_networks`
ADD FOREIGN KEY(`network_id`) REFERENCES `networks`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `wallets`
ADD FOREIGN KEY(`customer_id`) REFERENCES `customers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `wallets`
ADD FOREIGN KEY(`network_id`) REFERENCES `networks`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `wallet_screenings`
ADD FOREIGN KEY(`wallet_id`) REFERENCES `wallets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `wallet_screenings`
ADD FOREIGN KEY(`provider_id`) REFERENCES `providers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `quotes`
ADD FOREIGN KEY(`customer_id`) REFERENCES `customers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `quotes`
ADD FOREIGN KEY(`from_asset_id`) REFERENCES `assets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `quotes`
ADD FOREIGN KEY(`to_asset_id`) REFERENCES `assets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `quotes`
ADD FOREIGN KEY(`network_id`) REFERENCES `networks`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payments`
ADD FOREIGN KEY(`customer_id`) REFERENCES `customers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payments`
ADD FOREIGN KEY(`quote_id`) REFERENCES `quotes`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payments`
ADD FOREIGN KEY(`provider_id`) REFERENCES `providers`(`id`)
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
ALTER TABLE `conversions`
ADD FOREIGN KEY(`customer_id`) REFERENCES `customers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `conversions`
ADD FOREIGN KEY(`payment_id`) REFERENCES `payments`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `conversions`
ADD FOREIGN KEY(`quote_id`) REFERENCES `quotes`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `conversions`
ADD FOREIGN KEY(`provider_id`) REFERENCES `providers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `conversions`
ADD FOREIGN KEY(`from_asset_id`) REFERENCES `assets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `conversions`
ADD FOREIGN KEY(`to_asset_id`) REFERENCES `assets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `crypto_transfers`
ADD FOREIGN KEY(`customer_id`) REFERENCES `customers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `crypto_transfers`
ADD FOREIGN KEY(`conversion_id`) REFERENCES `conversions`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `crypto_transfers`
ADD FOREIGN KEY(`wallet_id`) REFERENCES `wallets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `crypto_transfers`
ADD FOREIGN KEY(`asset_id`) REFERENCES `assets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `crypto_transfers`
ADD FOREIGN KEY(`network_id`) REFERENCES `networks`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `crypto_transfers`
ADD FOREIGN KEY(`provider_id`) REFERENCES `providers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `settlements`
ADD FOREIGN KEY(`provider_id`) REFERENCES `providers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `settlements`
ADD FOREIGN KEY(`asset_id`) REFERENCES `assets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `settlement_items`
ADD FOREIGN KEY(`settlement_id`) REFERENCES `settlements`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `settlement_items`
ADD FOREIGN KEY(`payment_id`) REFERENCES `payments`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `settlement_items`
ADD FOREIGN KEY(`conversion_id`) REFERENCES `conversions`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `ledger_accounts`
ADD FOREIGN KEY(`asset_id`) REFERENCES `assets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `ledger_entries`
ADD FOREIGN KEY(`transaction_id`) REFERENCES `ledger_transactions`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `ledger_entries`
ADD FOREIGN KEY(`account_id`) REFERENCES `ledger_accounts`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `ledger_entries`
ADD FOREIGN KEY(`asset_id`) REFERENCES `assets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `balances`
ADD FOREIGN KEY(`asset_id`) REFERENCES `assets`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `quotes`
ADD FOREIGN KEY(`provider_id`) REFERENCES `providers`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;