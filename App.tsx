import React, { useState } from 'react';
import { View, Text, TextInput, Button, FlatList, StyleSheet, Alert } from 'react-native';

const API_URL = 'http://localhost:3000';

export default function App() {
  const [upload, setUpload] = useState('');
  const [list, setList] = useState<string[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const processUpload = async () => {
    if (!upload.trim()) {
      Alert.alert('Error', 'Please enter upload content');
      return;
    }
    setLoading(true);
    setError('');
    try {
      const res = await fetch(`${API_URL}/api/process`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ upload }),
      });
      if (!res.ok) throw new Error('API error');
      const data = await res.json();
      const newList = data.list || [];
      setList(newList);
      // Note: AsyncStorage 'lists' not persisted (dep missing)
    } catch (e) {
      setError('Failed to process. Check server at ' + API_URL);
    } finally {
      setLoading(false);
    }
  };

  return (
    <View style={styles.container}>
      <Text style={styles.title}>listit</Text>
      <TextInput
        style={styles.input}
        placeholder="Paste upload content here"
        value={upload}
        onChangeText={setUpload}
        multiline
      />
      <Button
        title={loading ? 'Processing...' : 'Process to List'}
        onPress={processUpload}
        disabled={loading}
      />
      {error ? <Text style={styles.error}>{error}</Text> : null}
      <Text style={styles.subtitle}>List ({list.length})</Text>
      <FlatList
        data={list}
        keyExtractor={(item, idx) => idx.toString()}
        renderItem={({ item }) => <Text style={styles.item}>{item}</Text>}
        style={styles.list}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 20, paddingTop: 60, backgroundColor: '#fff' },
  title: { fontSize: 28, fontWeight: 'bold', marginBottom: 20 },
  input: { borderWidth: 1, borderColor: '#ccc', padding: 12, fontSize: 16, minHeight: 100, marginBottom: 12, textAlignVertical: 'top' },
  subtitle: { fontSize: 18, marginTop: 20, marginBottom: 8 },
  item: { fontSize: 16, padding: 8, borderBottomWidth: 1, borderColor: '#eee' },
  list: { flex: 1 },
  error: { color: 'red', marginTop: 10 },
});
