import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

admin.initializeApp();
const db = admin.firestore();

// Map ephemeral rotating ids -> userId for privacy-preserving discovery.
export const resolveEphemeralId = functions.https.onCall(async (data, context) => {
  const eph: string = (data?.ephemeralId || '').toString();
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Auth required');
  }
  if (!eph || eph.length < 8) {
    throw new functions.https.HttpsError('invalid-argument', 'Bad ephemeralId');
  }
  const snap = await db.collection('ephemeralIds').doc(eph).get();
  if (!snap.exists) return null;
  const owner = snap.get('userId');
  const visible = snap.get('isVisible');
  const blocked: string[] = snap.get('blockedUserIds') || [];
  if (!visible) return null;
  if (blocked.includes(context.auth.uid)) return null;
  return { userId: owner };
});

// Server-authoritative rating update to mitigate tampering.
export const updateRating = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Auth required');
  }
  const targetUserId: string = data?.userId;
  const newRating: number = data?.rating;
  if (!targetUserId || typeof newRating !== 'number') {
    throw new functions.https.HttpsError('invalid-argument', 'Missing fields');
  }
  const clamped = Math.max(0, Math.min(5, newRating));
  await db.collection('users').doc(targetUserId).update({ rating: clamped, updatedAt: admin.firestore.FieldValue.serverTimestamp() });
  return { ok: true };
});


