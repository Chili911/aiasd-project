
import { useState } from 'react';
import {
  View,
  Text,
  TextInput,
  Pressable,
  StyleSheet,
  ActivityIndicator,
  ScrollView,
  Platform,
} from 'react-native';
import { router } from 'expo-router';
import { setAuthToken } from '../constants/auth';

const API_URL = Platform.OS === 'web'
  ? 'http://127.0.0.1:8000'
  : 'http://10.70.8.230:8000';

// serves: REQ-001
// serves: REQ-002

type WeatherData = {
  city: string;
  today: {
    temperature: number;
    condition: string;
    precipitation: string;
  };
  tomorrow: {
    temperature: number;
    condition: string;
    precipitation: string;
  };
};

async function apiRequest(path: string, options: RequestInit = {}) {
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 30000);

  try {
    const response = await fetch(`${API_URL}${path}`, {
      ...options,
      signal: controller.signal,
    });

    const data = await response.json().catch(() => null);

    if (!response.ok) {
      const detail = typeof data?.detail === 'string'
        ? data.detail
        : `Server error: ${response.status}`;

      throw new Error(detail);
    }

    if (data === null) {
      throw new Error('Invalid response from the server.');
    }

    return data;
  } catch (error) {
    if (controller.signal.aborted) {
      throw new Error('Request timed out. Please check the server connection.');
    }

    throw error;
  } finally {
    clearTimeout(timeout);
  }
}

export default function HomeScreen() {
  const [email, setEmail] = useState('');
  const [code, setCode] = useState('');
  const [loggedInEmail, setLoggedInEmail] = useState('');
  const [step, setStep] = useState<'email' | 'code' | 'dashboard'>('email');
  const [loading, setLoading] = useState(false);
  const [weather, setWeather] = useState<WeatherData | null>(null);
  const [errorMessage, setErrorMessage] = useState('');
  const [successMessage, setSuccessMessage] = useState('');

  async function requestCode() {
    setErrorMessage('');
    setSuccessMessage('');

    if (!email.trim()) {
      setErrorMessage('Please enter your email.');
      return;
    }

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
      setErrorMessage('Please enter a valid email address.');
      return;
    }

    setLoading(true);

    try {
      await apiRequest('/auth/code', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          email: email.trim().toLowerCase(),
        }),
      });

      setCode('');
      setStep('code');
      setSuccessMessage('Check your email for the 4-digit code.');
    } catch (error) {
      const message = error instanceof Error
        ? error.message
        : String(error);

      console.error('Request code failed:', message);
      setErrorMessage(message);
    } finally {
      setLoading(false);
    }
  }

  async function loadWeather() {
    setLoading(true);
    setErrorMessage('');

    try {
      const weatherData = await apiRequest('/api/weather?city=Istanbul');
      setWeather(weatherData);
    } catch (error) {
      const message = error instanceof Error
        ? error.message
        : String(error);

      console.error('Weather request failed:', message);
      setErrorMessage(`Could not load weather: ${message}`);
    } finally {
      setLoading(false);
    }
  }

  async function login() {
    setErrorMessage('');
    setSuccessMessage('');

    if (!/^\d{4}$/.test(code.trim())) {
      setErrorMessage('Please enter a valid 4-digit code.');
      return;
    }

    setLoading(true);

    try {
      const data = await apiRequest('/auth/login', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          email: email.trim().toLowerCase(),
          code: code.trim(),
        }),
      });

      if (typeof data.token !== 'string' || !data.token) {
        throw new Error('The server did not return a valid login token.');
      }

      const user = await apiRequest('/auth/me', {
        headers: {
          Authorization: `Bearer ${data.token}`,
        },
      });

      setAuthToken(data.token);
      setLoggedInEmail(user.email);
      setStep('dashboard');

      await loadWeather();
    } catch (error) {
      const message = error instanceof Error
        ? error.message
        : String(error);

      console.error('Login failed:', message);
      setErrorMessage(message);
    } finally {
      setLoading(false);
    }
  }

  function logout() {
    setAuthToken('');
    setStep('email');
    setEmail('');
    setCode('');
    setLoggedInEmail('');
    setWeather(null);
    setErrorMessage('');
    setSuccessMessage('');
  }

  return (
    <ScrollView contentContainerStyle={styles.container}>
      <Text style={styles.logo}>Weatherly</Text>
      <Text style={styles.subtitle}>Your weather, your style.</Text>

      {errorMessage !== '' && (
        <Text style={styles.error}>{errorMessage}</Text>
      )}

      {successMessage !== '' && (
        <Text style={styles.success}>{successMessage}</Text>
      )}

      {step === 'email' && (
        <>
          <Text style={styles.heading}>Welcome!</Text>
          <Text style={styles.description}>
            Enter your email to get started.
          </Text>

          <TextInput
            style={styles.input}
            placeholder="Email address"
            keyboardType="email-address"
            autoCapitalize="none"
            autoCorrect={false}
            editable={!loading}
            value={email}
            onChangeText={setEmail}
          />

          <Pressable
            style={[styles.button, loading && styles.disabled]}
            onPress={requestCode}
            disabled={loading}
          >
            {loading ? (
              <ActivityIndicator color="white" />
            ) : (
              <Text style={styles.buttonText}>Send code</Text>
            )}
          </Pressable>
        </>
      )}

      {step === 'code' && (
        <>
          <Text style={styles.heading}>Verify your email</Text>
          <Text style={styles.description}>
            Enter the 4-digit code sent to {email}.
          </Text>

          <TextInput
            style={styles.input}
            placeholder="4-digit code"
            keyboardType="number-pad"
            maxLength={4}
            editable={!loading}
            value={code}
            onChangeText={(value) => setCode(value.replace(/\D/g, ''))}
          />

          <Pressable
            style={[styles.button, loading && styles.disabled]}
            onPress={login}
            disabled={loading}
          >
            {loading ? (
              <ActivityIndicator color="white" />
            ) : (
              <Text style={styles.buttonText}>Verify and login</Text>
            )}
          </Pressable>

          <Pressable
            style={styles.secondaryButton}
            onPress={requestCode}
            disabled={loading}
          >
            <Text style={styles.secondaryText}>Resend code</Text>
          </Pressable>

          <Pressable
            style={styles.secondaryButton}
            disabled={loading}
            onPress={() => {
              setStep('email');
              setCode('');
              setErrorMessage('');
              setSuccessMessage('');
            }}
          >
            <Text style={styles.secondaryText}>Change email</Text>
          </Pressable>
        </>
      )}

      {step === 'dashboard' && (
        <>
          <Text style={styles.heading}>Hello!</Text>
          <Text style={styles.description}>{loggedInEmail}</Text>

          {loading && <ActivityIndicator color="#7354A5" />}

          {weather ? (
            <>
              <Text style={styles.city}>📍 {weather.city}</Text>

              <View style={styles.card}>
                <Text style={styles.cardTitle}>Today's Weather ☀️</Text>
                <Text style={styles.temperature}>
                  {weather.today.temperature}°C
                </Text>
                <Text style={styles.weatherText}>
                  {weather.today.condition}
                </Text>
                <Text style={styles.weatherText}>
                  Precipitation: {weather.today.precipitation}
                </Text>
              </View>

              <View style={styles.card}>
                <Text style={styles.cardTitle}>Tomorrow's Weather 🌧️</Text>
                <Text style={styles.temperature}>
                  {weather.tomorrow.temperature}°C
                </Text>
                <Text style={styles.weatherText}>
                  {weather.tomorrow.condition}
                </Text>
                <Text style={styles.weatherText}>
                  Precipitation: {weather.tomorrow.precipitation}
                </Text>
              </View>
            </>
          ) : !loading && (
            <Pressable style={styles.button} onPress={loadWeather}>
              <Text style={styles.buttonText}>Retry weather</Text>
            </Pressable>
          )}

          <Pressable
            style={styles.button}
            disabled={loading}
            onPress={() => router.push('/chat')}
          >
            <Text style={styles.buttonText}>Open Weatherly Chat 💬</Text>
          </Pressable>

          <Pressable
            style={styles.button}
            onPress={logout}
            disabled={loading}
          >
            <Text style={styles.buttonText}>Log out</Text>
          </Pressable>
        </>
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flexGrow: 1,
    backgroundColor: '#F4F0FA',
    justifyContent: 'center',
    padding: 28,
  },
  logo: {
    fontSize: 38,
    fontWeight: 'bold',
    color: '#7354A5',
    textAlign: 'center',
  },
  subtitle: {
    fontSize: 16,
    color: '#777',
    textAlign: 'center',
    marginBottom: 35,
  },
  heading: {
    fontSize: 27,
    fontWeight: 'bold',
    color: '#35264D',
    marginBottom: 12,
  },
  description: {
    fontSize: 15,
    color: '#666',
    marginBottom: 20,
  },
  city: {
    fontSize: 19,
    fontWeight: 'bold',
    color: '#7354A5',
    marginBottom: 15,
  },
  input: {
    backgroundColor: 'white',
    borderRadius: 12,
    padding: 16,
    fontSize: 16,
    marginBottom: 18,
    borderWidth: 1,
    borderColor: '#DDD3EA',
  },
  button: {
    backgroundColor: '#7354A5',
    padding: 17,
    borderRadius: 12,
    alignItems: 'center',
    marginTop: 12,
  },
  buttonText: {
    color: 'white',
    fontSize: 16,
    fontWeight: 'bold',
  },
  disabled: {
    opacity: 0.6,
  },
  secondaryButton: {
    padding: 12,
    alignItems: 'center',
  },
  secondaryText: {
    color: '#7354A5',
    fontSize: 15,
    fontWeight: 'bold',
  },
  error: {
    backgroundColor: '#FDE8E8',
    color: '#B91C1C',
    padding: 14,
    borderRadius: 10,
    marginBottom: 15,
    fontSize: 14,
  },
  success: {
    backgroundColor: '#E6F4EA',
    color: '#166534',
    padding: 14,
    borderRadius: 10,
    marginBottom: 15,
    fontSize: 14,
  },
  card: {
    backgroundColor: 'white',
    padding: 20,
    borderRadius: 16,
    marginBottom: 16,
  },
  cardTitle: {
    fontSize: 19,
    fontWeight: 'bold',
    color: '#35264D',
    marginBottom: 12,
  },
  temperature: {
    fontSize: 34,
    fontWeight: 'bold',
    color: '#7354A5',
  },
  weatherText: {
    fontSize: 16,
    color: '#666',
    marginTop: 6,
  },
});
