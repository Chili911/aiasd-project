import React, { useState } from 'react';
import {
  View,
  Text,
  TextInput,
  Pressable,
  ScrollView,
  StyleSheet,
  ActivityIndicator
} from 'react-native';
import { authToken } from '../constants/auth';

// serves: REQ-010

const API_URL = 'http://10.70.8.230:8000';

export default function ChatScreen() {
  const [message, setMessage] = useState('');
  const [answers, setAnswers] = useState<string[]>([]);
  const [loading, setLoading] = useState(false);
  const [reportedIndices, setReportedIndices] = useState<Record<number, boolean>>({});
  const [reportingIndex, setReportingIndex] = useState<number | null>(null);
  const [reportStatus, setReportStatus] = useState<Record<number, string>>({});

  async function sendMessage() {
    if (!message.trim() || loading) return;

    const userMessage = message.trim();
    setMessage('');
    setLoading(true);

    try {
      const response = await fetch(`${API_URL}/chat`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${authToken}`
        },
        body: JSON.stringify({ message: userMessage })
      });

      const data = await response.json();

      if (!response.ok) {
        throw new Error(data.detail || 'Chat request failed.');
      }

      const answer =
        data.response || data.reply || data.answer ||
        JSON.stringify(data);

      setAnswers(previous => [...previous, answer]);
    } catch (error: any) {
      setAnswers(previous => [
        ...previous,
        error.message || 'Could not connect to Weatherly.'
      ]);
    } finally {
      setLoading(false);
    }
  }

  async function reportAnswer(answerText: string, index: number) {
    if (reportingIndex !== null || reportedIndices[index]) return;

    setReportingIndex(index);
    setReportStatus(previous => ({ ...previous, [index]: '' }));

    try {
      const response = await fetch(`${API_URL}/chat/report`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${authToken}`
        },
        body: JSON.stringify({
          answer: answerText,
          reason: 'Reported from mobile chat screen'
        })
      });

      const data = await response.json().catch(() => ({}));

      if (!response.ok) {
        throw new Error(data.detail || 'Could not report answer.');
      }

      setReportedIndices(previous => ({ ...previous, [index]: true }));
      setReportStatus(previous => ({ ...previous, [index]: 'Reported' }));
    } catch (error: any) {
      setReportStatus(previous => ({
        ...previous,
        [index]: error.message || 'Report failed'
      }));
    } finally {
      setReportingIndex(null);
    }
  }

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Weatherly Chat</Text>
      <Text style={styles.subtitle}>
        Ask me about weather and outfit suggestions!
      </Text>

      <ScrollView style={styles.messages}>
        {answers.map((answer, index) => (
          <View key={index} style={styles.answerBox}>
            <View style={styles.answerHeader}>
              <Text style={styles.answerLabel}>AI answer</Text>
              <Pressable
                style={[
                  styles.reportButton,
                  reportedIndices[index] && styles.reportButtonDone
                ]}
                onPress={() => reportAnswer(answer, index)}
                disabled={reportingIndex === index || !!reportedIndices[index]}
              >
                <Text style={styles.reportButtonText}>
                  {reportingIndex === index
                    ? 'Sending...'
                    : reportedIndices[index]
                    ? 'Reported'
                    : 'Report'}
                </Text>
              </Pressable>
            </View>
            <Text style={styles.answer}>{answer}</Text>
            {!!reportStatus[index] && (
              <Text style={styles.reportStatusText}>{reportStatus[index]}</Text>
            )}
          </View>
        ))}

        {loading && <ActivityIndicator color="#B76E79" />}
      </ScrollView>

      <TextInput
        style={styles.input}
        placeholder="Ask a weather question..."
        value={message}
        onChangeText={setMessage}
        multiline
      />

      <Pressable style={styles.button} onPress={sendMessage}>
        <Text style={styles.buttonText}>Send</Text>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#FFF8F5',
    padding: 20,
    paddingTop: 60
  },
  title: {
    fontSize: 27,
    fontWeight: 'bold',
    color: '#B76E79'
  },
  subtitle: {
    color: '#777',
    marginTop: 8
  },
  messages: {
    flex: 1,
    marginVertical: 20
  },
  answerBox: {
    backgroundColor: '#F5E5E5',
    padding: 16,
    borderRadius: 14,
    marginBottom: 12
  },
  answerHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 8
  },
  answerLabel: {
    fontWeight: 'bold',
    color: '#B76E79'
  },
  reportButton: {
    backgroundColor: '#B76E79',
    paddingHorizontal: 10,
    paddingVertical: 5,
    borderRadius: 8
  },
  reportButtonDone: {
    backgroundColor: '#8A797D'
  },
  reportButtonText: {
    color: 'white',
    fontSize: 12,
    fontWeight: 'bold'
  },
  reportStatusText: {
    marginTop: 6,
    fontSize: 12,
    color: '#666'
  },
  answer: {
    color: '#333'
  },
  input: {
    backgroundColor: 'white',
    borderWidth: 1,
    borderColor: '#E5C7C7',
    borderRadius: 12,
    padding: 14,
    minHeight: 55
  },
  button: {
    backgroundColor: '#B76E79',
    padding: 16,
    borderRadius: 12,
    alignItems: 'center',
    marginTop: 12
  },
  buttonText: {
    color: 'white',
    fontWeight: 'bold'
  }
});