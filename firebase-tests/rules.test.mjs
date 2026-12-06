import { readFileSync } from 'node:fs';
import { test, before, after, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import { doc, setDoc, getDoc, getDocs, collection, query, where, updateDoc,
  deleteDoc, writeBatch, serverTimestamp, Timestamp, runTransaction } from 'firebase/firestore';

let env;
const phoneA = '+201001234567';
const phoneB = '+201001234568';
const user = (uid, phone) => env.authenticatedContext(uid, { phone_number: phone }).firestore();
const chatData = () => ({ members: ['alice', 'bob'], names: { alice: 'Alice', bob: 'Bob' },
  phones: [phoneA, phoneB], name: 'Bob', isGroup: false, createdBy: 'alice',
  createdAt: serverTimestamp(), updatedAt: serverTimestamp(), lastMessage: '', lastSenderId: 'alice', lastMessageId: '' });
async function seedChat() { await setDoc(doc(user('alice', phoneA), 'chats/direct_alice_bob'), chatData()); }
async function send(db, sender = 'alice', id = 'm1') {
  const batch = writeBatch(db);
  batch.set(doc(db, `chats/direct_alice_bob/messages/${id}`), {
    text: 'Hello', senderId: sender, createdAt: serverTimestamp(), reactions: {}, replyTo: null,
  });
  batch.update(doc(db, 'chats/direct_alice_bob'), {
    lastMessage: 'Hello', lastSenderId: sender, lastMessageId: id, updatedAt: serverTimestamp(),
  });
  return batch.commit();
}

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-whatsapp-round34',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
beforeEach(async () => { await env.clearFirestore(); });
after(async () => { await env?.cleanup(); });

test('phone owner can publish profile and directory; other accounts cannot impersonate', async () => {
  const db = user('alice', phoneA);
  await assertSucceeds(setDoc(doc(db, 'profiles/alice'), { name: 'Alice', bio: '', avatar: '', phone: phoneA }));
  await assertSucceeds(setDoc(doc(db, `directory/${phoneA}`), { uid: 'alice', name: 'Alice' }));
  await assertFails(setDoc(doc(user('bob', phoneB), `directory/${phoneA}`), { uid: 'bob', name: 'Fake' }));
  await assertFails(getDoc(doc(user('bob', phoneB), 'profiles/alice')));
  await assertFails(setDoc(doc(db, 'profiles/alice'), { name: 'A', bio: '', avatar: '', phone: phoneB }));
});
test('directory permits exact authenticated lookup but no listing or anonymous access', async () => {
  const db = user('alice', phoneA);
  await setDoc(doc(db, `directory/${phoneA}`), { uid: 'alice', name: 'Alice' });
  await assertSucceeds(getDoc(doc(user('bob', phoneB), `directory/${phoneA}`)));
  await assertFails(getDocs(collection(db, 'directory')));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), `directory/${phoneA}`)));
});
test('direct conversation transaction can read a missing document then create it', async () => {
  const db = user('alice', phoneA);
  await assertSucceeds(runTransaction(db, async tx => {
    const ref = doc(db, 'chats/direct_alice_bob');
    const existing = await tx.get(ref);
    if (!existing.exists()) tx.set(ref, chatData());
  }));
  await assertSucceeds(getDoc(doc(user('bob', phoneB), 'chats/direct_alice_bob')));
});
test('chat list must be scoped to membership', async () => {
  await seedChat();
  const db = user('bob', phoneB);
  const result = await assertSucceeds(getDocs(query(collection(db, 'chats'), where('members', 'array-contains', 'bob'))));
  assert.equal(result.size, 1);
  await assertFails(getDocs(collection(db, 'chats')));
  await assertFails(getDoc(doc(user('mallory', '+201001234569'), 'chats/direct_alice_bob')));
});
test('members can send atomically and recipients read the message', async () => {
  await seedChat();
  await assertSucceeds(send(user('alice', phoneA)));
  const received = await assertSucceeds(getDoc(doc(user('bob', phoneB), 'chats/direct_alice_bob/messages/m1')));
  assert.equal(received.data().text, 'Hello');
  await assertSucceeds(send(user('bob', phoneB), 'bob', 'm2'));
});
test('nonmembers cannot read or send; members cannot forge a sender or preview', async () => {
  await seedChat();
  await send(user('alice', phoneA));
  const stranger = user('mallory', '+201001234569');
  await assertFails(getDoc(doc(stranger, 'chats/direct_alice_bob/messages/m1')));
  await assertFails(send(stranger, 'mallory', 'm3'));
  await assertFails(send(user('bob', phoneB), 'alice', 'm4'));
  await assertFails(updateDoc(doc(user('bob', phoneB), 'chats/direct_alice_bob'), {
    lastMessage: 'Fake', lastSenderId: 'bob', lastMessageId: 'm1', updatedAt: serverTimestamp(),
  }));
});
test('members cannot change membership, overwrite text or delete everyone’s messages', async () => {
  await seedChat();
  const db = user('alice', phoneA);
  await send(db);
  await assertFails(updateDoc(doc(db, 'chats/direct_alice_bob'), { members: ['alice', 'mallory'] }));
  await assertFails(updateDoc(doc(db, 'chats/direct_alice_bob/messages/m1'), { text: 'Edited' }));
  await assertFails(deleteDoc(doc(db, 'chats/direct_alice_bob/messages/m1')));
});
test('reactions are restricted to the caller’s key', async () => {
  await seedChat();
  await send(user('alice', phoneA));
  const ref = doc(user('bob', phoneB), 'chats/direct_alice_bob/messages/m1');
  await assertSucceeds(updateDoc(ref, { 'reactions.bob': '👍' }));
  await assertFails(updateDoc(ref, { 'reactions.alice': '❤️' }));
});
test('archive, star, read and delete-for-me metadata is private', async () => {
  await seedChat();
  const path = 'profiles/alice/chatPreferences/direct_alice_bob';
  await assertSucceeds(setDoc(doc(user('alice', phoneA), path), {
    starred: ['m1'], hiddenMessages: ['m2'], isArchived: true, readAt: serverTimestamp(),
  }));
  await assertFails(getDoc(doc(user('bob', phoneB), path)));
  await assertFails(updateDoc(doc(user('bob', phoneB), path), { starred: [] }));
});
test('status audience, ownership and viewer updates are enforced', async () => {
  const alice = user('alice', phoneA);
  await assertSucceeds(setDoc(doc(alice, 'stories/s1'), {
    ownerId: 'alice', ownerName: 'Alice', audience: ['alice', 'bob'], text: 'Hello status',
    color: 0xff00a884, createdAt: serverTimestamp(),
    expiresAt: Timestamp.fromMillis(Date.now() + 23 * 60 * 60 * 1000), viewedBy: {},
  }));
  const bob = user('bob', phoneB);
  await assertSucceeds(getDocs(query(collection(bob, 'stories'), where('audience', 'array-contains', 'bob'))));
  await assertSucceeds(updateDoc(doc(bob, 'stories/s1'), { 'viewedBy.bob': 'Bob' }));
  await assertFails(updateDoc(doc(bob, 'stories/s1'), { 'viewedBy.alice': 'Alice' }));
  await assertFails(deleteDoc(doc(bob, 'stories/s1')));
  await assertFails(getDoc(doc(user('mallory', '+201001234569'), 'stories/s1')));
  await assertSucceeds(deleteDoc(doc(alice, 'stories/s1')));
});
test('invalid and oversized message bodies are rejected', async () => {
  await seedChat();
  const ref = doc(user('alice', phoneA), 'chats/direct_alice_bob/messages/m1');
  const base = { senderId: 'alice', createdAt: serverTimestamp(), reactions: {}, replyTo: null };
  await assertFails(setDoc(ref, { ...base, text: '' }));
  await assertFails(setDoc(ref, { ...base, text: 'x'.repeat(10001) }));
  await assertFails(setDoc(ref, { ...base, text: 'x', admin: true }));
});
