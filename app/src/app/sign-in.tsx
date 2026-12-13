import { useState } from 'react';
import {
  ActivityIndicator,
  Image,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { useSession } from '@/contexts/auth-context';
import { ApiError, isDemoApiMode } from '@/lib/api-client';

const colors = {
  background: '#F5F7F6',
  ink: '#04201A',
  muted: '#77827E',
  green: '#19C79A',
  line: '#E5EAE7',
  white: '#FFFFFF',
  danger: '#C93B3B',
  dangerBg: '#FCECEC',
};

export default function SignInScreen() {
  const { signIn } = useSession();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);

  const demoMode = isDemoApiMode();

  async function handleSignIn() {
    if (submitting) {
      return;
    }

    const normalizedEmail = email.trim();
    if (!demoMode && (!normalizedEmail || !password)) {
      setErrorMessage('Enter your e-mail and password to continue.');
      return;
    }

    setSubmitting(true);
    setErrorMessage(null);
    try {
      await signIn({
        email: normalizedEmail || 'demo@stableway.app',
        password,
      });
    } catch (error) {
      if (error instanceof ApiError) {
        setErrorMessage(error.message);
      } else {
        setErrorMessage('Unable to sign in right now. Please try again.');
      }
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <SafeAreaView style={styles.safeArea}>
      <ScrollView
        contentContainerStyle={styles.scrollContent}
        keyboardShouldPersistTaps="handled"
        showsVerticalScrollIndicator={false}
      >
        <View style={styles.content}>
          <View style={styles.brand}>
            <Image
              source={require('@/assets/images/stableway-icon.png')}
              style={styles.brandLogo}
              resizeMode="contain"
            />
            <Text style={styles.brandName}>StableWay</Text>
          </View>

          <View style={styles.intro}>
            <Text style={styles.eyebrow}>YOUR FINANCIAL LIFE, EASIER</Text>
            <Text style={styles.title}>Good to see you{"\n"}again!</Text>
            <Text style={styles.subtitle}>
              Access your account and take control of your finances.
            </Text>
          </View>

          <View style={styles.form}>
            <View style={styles.fieldGroup}>
              <Text style={styles.label}>E-MAIL</Text>
              <TextInput
                accessibilityLabel="E-mail"
                autoCapitalize="none"
                autoComplete="email"
                keyboardType="email-address"
                placeholder="example@gmail.com"
                placeholderTextColor="#A0AAA5"
                returnKeyType="next"
                value={email}
                onChangeText={setEmail}
                style={styles.input}
              />
            </View>

            <View style={styles.fieldGroup}>
              <View style={styles.passwordLabelRow}>
                <Text style={styles.label}>PASSWORD</Text>
              </View>
              <TextInput
                accessibilityLabel="Password"
                autoComplete="current-password"
                placeholder="Enter your password"
                placeholderTextColor="#A0AAA5"
                secureTextEntry
                value={password}
                onChangeText={setPassword}
                onSubmitEditing={handleSignIn}
                style={styles.input}
              />
            </View>

            {errorMessage ? (
              <View style={styles.errorBanner}>
                <Text style={styles.errorText}>{errorMessage}</Text>
              </View>
            ) : null}

            <Pressable
              accessibilityRole="button"
              disabled={submitting}
              onPress={handleSignIn}
              style={({ pressed }) => [
                styles.submitButton,
                (pressed || submitting) && styles.pressed,
              ]}
            >
              {submitting ? (
                <ActivityIndicator color={colors.ink} />
              ) : (
                <>
                  <Text style={styles.submitButtonText}>Sign in →</Text>
                  <Text style={styles.submitArrow}>→</Text>
                </>
              )}
            </Pressable>
          </View>

          <View style={styles.footer}>
            {demoMode ? (
              <Text style={styles.footerText}>
                Demo mode · Set EXPO_PUBLIC_API_URL to connect your API
              </Text>
            ) : null}
          </View>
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
  scrollContent: {
    flexGrow: 1,
    justifyContent: 'center',
    paddingHorizontal: 24,
    paddingVertical: 28,
  },
  content: {
    alignSelf: 'center',
    width: '100%',
    maxWidth: 420,
  },
  brand: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    marginBottom: 52,
  },
  brandLogo: {
    width: 40,
    height: 40,
    borderRadius: 10,
  },
  brandName: {
    color: colors.ink,
    fontSize: 23,
    fontWeight: '700',
    letterSpacing: -0.8,
  },
  intro: {
    marginBottom: 34,
  },
  eyebrow: {
    marginBottom: 14,
    color: colors.green,
    fontSize: 11,
    fontWeight: '700',
    letterSpacing: 1.4,
  },
  title: {
    color: colors.ink,
    fontSize: 38,
    fontWeight: '700',
    letterSpacing: -1.5,
    lineHeight: 44,
  },
  subtitle: {
    maxWidth: 330,
    marginTop: 12,
    color: colors.muted,
    fontSize: 15,
    lineHeight: 23,
  },
  form: {
    gap: 20,
  },
  fieldGroup: {
    gap: 9,
  },
  label: {
    color: colors.ink,
    fontSize: 11,
    fontWeight: '700',
    letterSpacing: 1,
  },
  passwordLabelRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  input: {
    minHeight: 54,
    paddingHorizontal: 16,
    borderWidth: 1,
    borderColor: colors.line,
    borderRadius: 14,
    backgroundColor: colors.white,
    color: colors.ink,
    fontSize: 15,
  },
  errorBanner: {
    paddingHorizontal: 14,
    paddingVertical: 11,
    borderRadius: 12,
    backgroundColor: colors.dangerBg,
  },
  errorText: {
    color: colors.danger,
    fontSize: 13,
    fontWeight: '600',
  },
  submitButton: {
    minHeight: 56,
    marginTop: 6,
    paddingHorizontal: 20,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: 15,
    backgroundColor: colors.green,
  },
  submitButtonText: {
    color: colors.ink,
    fontSize: 18,
    fontWeight: '700',
    backgroundColor: colors.green,
    height: 35,
    width: 200,
    marginLeft: 60,
    borderRadius: 15,
    textAlign: 'center',
    textAlignVertical: 'center',
  },
  submitArrow: {
    color: colors.white,
    fontSize: 20,
    fontWeight: '500',
  },
  pressed: {
    opacity: 0.8,
  },
  footer: {
    flexDirection: 'row',
    justifyContent: 'center',
    alignItems: 'center',
    gap: 8,
    marginTop: 38,
  },
  footerText: {
    color: colors.muted,
    fontSize: 12,
    textAlign: 'center',
  },
});
