import { useState } from 'react';
import {
  Image,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { Can } from '@/components/can';
import { useSession } from '@/contexts/auth-context';
import { isDemoApiMode } from '@/lib/api-client';
import type { PermissionCode } from '@/types/auth';

const colors = {
  background: '#F4F7F5',
  ink: '#11251F',
  muted: '#78867F',
  green: '#087F5B',
  deepGreen: '#064B3A',
  mint: '#DDF5EA',
  white: '#FFFFFF',
  line: '#E5ECE8',
  orange: '#F6A94A',
  purple: '#8571E8',
  blue: '#5589E8',
};

interface QuickAction {
  label: string;
  symbol: string;
  color: string;
  permission: PermissionCode;
}

const actions: QuickAction[] = [
  {
    label: 'Quote',
    symbol: 'Q',
    color: '#DDF5EA',
    permission: 'quotes:create',
  },
  {
    label: 'Send',
    symbol: '↗',
    color: '#E7EEFF',
    permission: 'crypto_transfers:create',
  },
  {
    label: 'Receive',
    symbol: '↙',
    color: '#FFF1DF',
    permission: 'payments:create',
  },
  {
    label: 'Refund',
    symbol: '↺',
    color: '#EEE9FF',
    permission: 'refunds:create',
  },
];

const assets = [
  { ticker: 'BTC', name: 'Bitcoin', symbol: 'B', color: colors.orange },
  { ticker: 'ETH', name: 'Ethereum', symbol: 'E', color: colors.purple },
  { ticker: 'USDC', name: 'USD Coin', symbol: '$', color: colors.blue },
];

export default function HomeScreen() {
  const { organization, organizations, role, signOut, switchOrganization } =
    useSession();
  const [balanceVisible, setBalanceVisible] = useState(true);
  const demoMode = isDemoApiMode();

  const nextOrganization = organizations.find(
    (item) => item.id !== organization?.id,
  );

  return (
    <SafeAreaView style={styles.safeArea}>
      <ScrollView
        contentContainerStyle={styles.content}
        showsVerticalScrollIndicator={false}
      >
        <View style={styles.header}>
          <View style={styles.topBar}>
            <View style={styles.brand}>
              <View style={styles.brandMark}>
                <Image
                  source={require('@/assets/images/stableway-icon.png')}
                  style={styles.brandLogo}
                  resizeMode="contain"
                />
              </View>
              <Text style={styles.brandName}>StableWay</Text>
            </View>
            <Pressable
              accessibilityRole="button"
              accessibilityLabel="Sair da conta"
              onPress={() => {
                void signOut();
              }}
              style={({ pressed }) => [
                styles.profileButton,
                pressed && styles.pressed,
              ]}
            >
              <Text style={styles.profileInitial}>Log out</Text>
            </Pressable>
          </View>

          <View style={styles.greetingBlock}>
            <Text style={styles.eyebrow}>YOUR DIGITAL BANK ACCOUNT</Text>
            <Text style={styles.greeting}>Your money, without borders.</Text>
            <Text style={styles.greetingNote}>
              Pay in your local currency and explore the crypto universe.
            </Text>
          </View>
        </View>

        <View style={styles.balanceCard}>
          <View style={styles.cardOrb} />
          <View style={styles.balanceTop}>
            <View>
              <Text style={styles.balanceLabel}>Total assets</Text>
              <View style={styles.accountTag}>
                <View style={styles.statusDot} />
                <Text style={styles.accountTagText}>
                  {organization?.name ?? 'Account'} · {role?.name ?? 'Member'}
                </Text>
              </View>
            </View>
            <Pressable
              accessibilityRole="button"
              accessibilityLabel={
                balanceVisible ? 'Hide balance' : 'Show balance'
              }
              onPress={() => setBalanceVisible((visible) => !visible)}
              style={({ pressed }) => [
                styles.visibilityButton,
                pressed && styles.pressed,
              ]}
            >
              <Text style={styles.visibilityText}>
                {balanceVisible ? 'Hide' : 'Show'}
              </Text>
            </Pressable>
          </View>
          <Text style={styles.balanceValue}>
            {balanceVisible ? '$ 0,00' : '$ ••••••'}
          </Text>
          <View style={styles.balanceBottom}>
            <Text style={styles.balanceNote}>Available balance</Text>
            <View style={styles.currencyTag}>
              <Text style={styles.currencyTagText}>USD</Text>
            </View>
          </View>
          <View style={styles.cardDivider} />
          {nextOrganization ? (
            <Pressable
              accessibilityRole="button"
              onPress={() => {
                void switchOrganization(nextOrganization.id);
              }}
              style={({ pressed }) => [
                styles.cardFooter,
                pressed && styles.pressed,
              ]}
            >
              <Text style={styles.cardFooterText}>
                Switch to {nextOrganization.name}
              </Text>
              <Text style={styles.cardFooterArrow}>→</Text>
            </Pressable>
          ) : (
            <View style={styles.cardFooter}>
              <Text style={styles.cardFooterText}>
                Your account StableWay
              </Text>
              <Text style={styles.cardFooterArrow}>→</Text>
            </View>
          )}
        </View>

        <Can
          anyOf={[
            'quotes:create',
            'crypto_transfers:create',
            'payments:create',
            'refunds:create',
          ]}
        >
          <View style={styles.section}>
            <View style={styles.sectionHeading}>
              <Text style={styles.sectionTitle}>What you need?</Text>
              <Text style={styles.sectionHint}>Quick actions</Text>
            </View>
            <View style={styles.actions}>
              {actions.map((action) => (
                <Can key={action.label} permission={action.permission}>
                  <View style={styles.action}>
                    <View
                      style={[
                        styles.actionIcon,
                        { backgroundColor: action.color },
                      ]}
                    >
                      <Text style={styles.actionSymbol}>{action.symbol}</Text>
                    </View>
                    <Text style={styles.actionLabel}>{action.label}</Text>
                  </View>
                </Can>
              ))}
            </View>
          </View>
        </Can>

        <Can permission="conversions:read">
          <View style={styles.section}>
            <View style={styles.sectionHeading}>
              <Text style={styles.sectionTitle}>Your Wallet</Text>
              <Text style={styles.sectionHint}>CRIPTO</Text>
            </View>
            <View style={styles.walletCard}>
              <View style={styles.walletIntro}>
                <View>
                  <Text style={styles.walletTitle}>Digital Assets</Text>
                  <Text style={styles.walletSubtitle}>
                    A single place to track your assets
                  </Text>
                </View>
                <View style={styles.walletBadge}>
                  <Text style={styles.walletBadgeText}>3 ATIVOS</Text>
                </View>
              </View>
              <View style={styles.assetList}>
                {assets.map((asset, index) => (
                  <View
                    key={asset.ticker}
                    style={[
                      styles.assetRow,
                      index < assets.length - 1 && styles.assetDivider,
                    ]}
                  >
                    <View
                      style={[
                        styles.assetIcon,
                        { backgroundColor: asset.color },
                      ]}
                    >
                      <Text style={styles.assetSymbol}>{asset.symbol}</Text>
                    </View>
                    <View style={styles.assetNameGroup}>
                      <Text style={styles.assetTicker}>{asset.ticker}</Text>
                      <Text style={styles.assetName}>{asset.name}</Text>
                    </View>
                    <Text style={styles.assetBalance}>0,00</Text>
                  </View>
                ))}
              </View>
              <Text style={styles.walletFootnote}>Real-Time Prices</Text>
            </View>
          </View>
        </Can>

        <View style={styles.promoCard}>
          <View style={styles.promoIcon}>
            <Text style={styles.promoIconText}>↗</Text>
          </View>
          <View style={styles.promoCopy}>
            <Text style={styles.promoEyebrow}>BUILT TO GO FURTHER</Text>
            <Text style={styles.promoTitle}>Borderless payments</Text>
            <Text style={styles.promoDescription}>
              A simple experience bridging traditional money and crypto.
            </Text>
          </View>
          <Text style={styles.promoArrow}>→</Text>
        </View>

        <Can
          permission="payments:read"
          fallback={
            <View style={styles.emptyState}>
              <Text style={styles.emptyTitle}>Restricted activity view</Text>
              <Text style={styles.emptyDescription}>
                Your role does not include payment history visibility.
              </Text>
            </View>
          }
        >
          <View style={styles.section}>
            <View style={styles.sectionHeading}>
              <Text style={styles.sectionTitle}>Moviments</Text>
              <Text style={styles.sectionHint}>RECENT</Text>
            </View>
            <View style={styles.emptyState}>
              <View style={styles.emptyIcon}>
                <Text style={styles.emptyIconText}>↔</Text>
              </View>
              <Text style={styles.emptyTitle}>Your activity begins here</Text>
              <Text style={styles.emptyDescription}>
                When you make a payment or transfer, the details appear in this
                area.
              </Text>
            </View>
          </View>
        </Can>

        <View style={styles.securityNote}>
          <View style={styles.securityDot} />
          <Text style={styles.securityText}>
            {demoMode
              ? 'Demo environment · Permissions loaded from mock /me'
              : 'Permissions synchronized with API'}
          </Text>
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safeArea: {
    flex: 1,
    backgroundColor: colors.background,
  },
  content: {
    width: '100%',
    maxWidth: 520,
    alignSelf: 'center',
    padding: 22,
    paddingBottom: 44,
    gap: 27,
  },
  header: {
    gap: 26,
  },
  topBar: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  brand: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
  },
  brandLogo: {
    width: 40,
    height: 40,
    borderRadius: 10,
  },
  brandMark: {
    width: 38,
    height: 38,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: 13,
    backgroundColor: colors.green,
  },
  brandName: {
    color: colors.ink,
    fontSize: 21,
    fontWeight: '700',
    letterSpacing: -0.7,
  },
  profileButton: {
    width: 90,
    height: 42,
    alignItems: 'center',
    justifyContent: 'center',
    borderWidth: 1,
    borderColor: colors.green,
    borderRadius: 15,
    backgroundColor: colors.white,
  },
  profileInitial: {
    color: colors.green,
    fontSize: 15,
    fontWeight: '700',
    width: 60,
    textAlign: 'center',
  },
  pressed: {
    opacity: 0.72,
  },
  greetingBlock: {
    gap: 7,
  },
  eyebrow: {
    color: colors.green,
    fontSize: 10,
    fontWeight: '800',
    letterSpacing: 1.4,
  },
  greeting: {
    color: colors.ink,
    fontSize: 25,
    fontWeight: '700',
    letterSpacing: -0.9,
    lineHeight: 31,
  },
  greetingNote: {
    color: colors.muted,
    fontSize: 14,
    lineHeight: 20,
  },
  balanceCard: {
    overflow: 'hidden',
    minHeight: 224,
    padding: 22,
    borderRadius: 24,
    backgroundColor: colors.deepGreen,
  },
  cardOrb: {
    position: 'absolute',
    top: -82,
    right: -52,
    width: 205,
    height: 205,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.10)',
    borderRadius: 103,
    backgroundColor: 'rgba(255,255,255,0.035)',
  },
  balanceTop: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    justifyContent: 'space-between',
  },
  balanceLabel: {
    color: '#B5D9CC',
    fontSize: 10,
    fontWeight: '800',
    letterSpacing: 1.2,
  },
  accountTag: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    marginTop: 9,
  },
  statusDot: {
    width: 6,
    height: 6,
    borderRadius: 3,
    backgroundColor: '#7CE3B7',
  },
  accountTagText: {
    color: '#B5D9CC',
    fontSize: 9,
    fontWeight: '700',
    letterSpacing: 0.7,
  },
  visibilityButton: {
    minHeight: 34,
    justifyContent: 'center',
    paddingHorizontal: 10,
    borderRadius: 11,
    backgroundColor: 'rgba(255,255,255,0.12)',
  },
  visibilityText: {
    color: colors.white,
    fontSize: 11,
    fontWeight: '600',
  },
  balanceValue: {
    marginTop: 20,
    color: colors.white,
    fontSize: 36,
    fontWeight: '700',
    letterSpacing: -1.3,
  },
  balanceBottom: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 9,
    marginTop: 5,
  },
  balanceNote: {
    color: '#B5D9CC',
    fontSize: 12,
  },
  currencyTag: {
    paddingHorizontal: 7,
    paddingVertical: 3,
    borderRadius: 6,
    backgroundColor: 'rgba(255,255,255,0.12)',
  },
  currencyTagText: {
    color: colors.white,
    fontSize: 9,
    fontWeight: '800',
    letterSpacing: 0.5,
  },
  cardDivider: {
    height: 1,
    marginTop: 19,
    marginBottom: 12,
    backgroundColor: 'rgba(255,255,255,0.16)',
  },
  cardFooter: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  cardFooterText: {
    color: '#D7EBE3',
    fontSize: 11,
    fontWeight: '600',
  },
  cardFooterArrow: {
    color: colors.white,
    fontSize: 17,
  },
  section: {
    gap: 14,
  },
  sectionHeading: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  sectionTitle: {
    color: colors.ink,
    fontSize: 17,
    fontWeight: '700',
    letterSpacing: -0.35,
  },
  sectionHint: {
    color: colors.muted,
    fontSize: 9,
    fontWeight: '800',
    letterSpacing: 1,
  },
  actions: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    gap: 10,
  },
  action: {
    flex: 1,
    minHeight: 91,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 9,
    borderWidth: 1,
    borderColor: colors.line,
    borderRadius: 17,
    backgroundColor: colors.white,
  },
  actionIcon: {
    width: 39,
    height: 39,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: 14,
  },
  actionSymbol: {
    color: colors.ink,
    fontSize: 17,
    fontWeight: '700',
  },
  actionLabel: {
    color: colors.ink,
    fontSize: 11,
    fontWeight: '600',
  },
  walletCard: {
    paddingHorizontal: 16,
    paddingTop: 17,
    paddingBottom: 13,
    borderWidth: 1,
    borderColor: colors.line,
    borderRadius: 19,
    backgroundColor: colors.white,
  },
  walletIntro: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    marginBottom: 12,
  },
  walletTitle: {
    color: colors.ink,
    fontSize: 14,
    fontWeight: '700',
  },
  walletSubtitle: {
    marginTop: 4,
    color: colors.muted,
    fontSize: 11,
  },
  walletBadge: {
    paddingHorizontal: 8,
    paddingVertical: 6,
    borderRadius: 8,
    backgroundColor: colors.mint,
  },
  walletBadgeText: {
    color: colors.green,
    fontSize: 9,
    fontWeight: '800',
    letterSpacing: 0.5,
  },
  assetList: {
    borderTopWidth: 1,
    borderTopColor: colors.line,
  },
  assetRow: {
    minHeight: 59,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 11,
  },
  assetDivider: {
    borderBottomWidth: 1,
    borderBottomColor: colors.line,
  },
  assetIcon: {
    width: 35,
    height: 35,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: 13,
  },
  assetSymbol: {
    color: colors.white,
    fontSize: 14,
    fontWeight: '800',
  },
  assetNameGroup: {
    flex: 1,
    gap: 3,
  },
  assetTicker: {
    color: colors.ink,
    fontSize: 12,
    fontWeight: '700',
  },
  assetName: {
    color: colors.muted,
    fontSize: 10,
  },
  assetBalance: {
    color: colors.ink,
    fontSize: 12,
    fontWeight: '600',
  },
  walletFootnote: {
    marginTop: 8,
    color: colors.muted,
    fontSize: 10,
  },
  promoCard: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 13,
    padding: 16,
    borderWidth: 1,
    borderColor: '#D7EBE2',
    borderRadius: 19,
    backgroundColor: '#EAF6F0',
  },
  promoIcon: {
    width: 41,
    height: 41,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: 14,
    backgroundColor: colors.green,
  },
  promoIconText: {
    color: colors.white,
    fontSize: 19,
    fontWeight: '700',
  },
  promoCopy: {
    flex: 1,
    gap: 4,
  },
  promoEyebrow: {
    color: colors.green,
    fontSize: 8,
    fontWeight: '800',
    letterSpacing: 0.9,
  },
  promoTitle: {
    color: colors.ink,
    fontSize: 13,
    fontWeight: '700',
  },
  promoDescription: {
    color: colors.muted,
    fontSize: 10,
    lineHeight: 15,
  },
  promoArrow: {
    color: colors.green,
    fontSize: 17,
  },
  emptyState: {
    alignItems: 'center',
    gap: 8,
    paddingHorizontal: 24,
    paddingVertical: 23,
    borderWidth: 1,
    borderColor: colors.line,
    borderRadius: 18,
    backgroundColor: colors.white,
  },
  emptyIcon: {
    width: 40,
    height: 40,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 2,
    borderRadius: 14,
    backgroundColor: colors.mint,
  },
  emptyIconText: {
    color: colors.green,
    fontSize: 18,
    fontWeight: '700',
  },
  emptyTitle: {
    color: colors.ink,
    fontSize: 13,
    fontWeight: '700',
    textAlign: 'center',
  },
  emptyDescription: {
    maxWidth: 270,
    color: colors.muted,
    fontSize: 11,
    lineHeight: 17,
    textAlign: 'center',
  },
  securityNote: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 7,
    paddingTop: 1,
  },
  securityDot: {
    width: 6,
    height: 6,
    borderRadius: 3,
    backgroundColor: colors.green,
  },
  securityText: {
    color: colors.muted,
    fontSize: 10,
    textAlign: 'center',
  },
});
