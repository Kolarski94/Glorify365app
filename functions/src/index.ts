import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { z } from 'zod';

admin.initializeApp();
const db = admin.firestore();

function assertAdmin(context: functions.https.CallableContext) {
  if (!(context.auth && context.auth.token && context.auth.token['admin'] === true)) {
    throw new functions.https.HttpsError('permission-denied', 'Admins only');
  }
}

const UpsertBookSchema = z.object({
  bookId: z.string().min(1).optional(),
  title: z.string().min(1),
  author: z.string().optional().default(''),
  description: z.string().optional().default(''),
  coverImageUrl: z.string().optional().default(''),
  genres: z.array(z.string()).optional().default([]),
  summary: z.array(z.string()).optional().default([]),
  audioUrl: z.string().optional(),
  impressions: z.array(z.string()).optional(),
  chapterCount: z.number().int().nonnegative().optional(),
  estimatedReadingTime: z.number().int().nonnegative().optional(),
  aboutAuthor: z.string().optional(),
  chapterTitles: z.array(z.string()).optional(),
  podcastUrl: z.string().optional(),
  lectureUrl: z.string().optional(),
});

export const upsertBook = functions.https.onCall(async (data: unknown, context) => {
  assertAdmin(context);
  const parsed = UpsertBookSchema.safeParse(data);
  if (!parsed.success) {
    throw new functions.https.HttpsError('invalid-argument', parsed.error.message);
  }
  const payload = parsed.data;
  const ref = payload.bookId
    ? db.collection('books').doc(payload.bookId)
    : db.collection('books').doc();
  const bookId = ref.id;
  await ref.set({
    bookId,
    title: payload.title,
    author: payload.author,
    description: payload.description,
    coverImageUrl: payload.coverImageUrl,
    genres: payload.genres,
    summary: payload.summary,
    audioUrl: payload.audioUrl ?? null,
    impressions: payload.impressions ?? null,
    chapterCount: payload.chapterCount ?? null,
    estimatedReadingTime: payload.estimatedReadingTime ?? null,
    aboutAuthor: payload.aboutAuthor ?? null,
    chapterTitles: payload.chapterTitles ?? null,
    podcastUrl: payload.podcastUrl ?? null,
    lectureUrl: payload.lectureUrl ?? null,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  }, { merge: true });

  await db.collection('audit_logs').add({
    type: 'UPSERT_BOOK',
    bookId: payload.bookId,
    adminUid: context.auth?.uid,
    ts: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { ok: true, bookId };
});

const DeleteBookSchema = z.object({
  bookId: z.string().min(1),
});

export const deleteBook = functions.https.onCall(async (data, context) => {
  assertAdmin(context);
  const parsed = DeleteBookSchema.safeParse(data);
  if (!parsed.success) {
    throw new functions.https.HttpsError('invalid-argument', parsed.error.message);
  }
  const { bookId } = parsed.data;
  await db.collection('books').doc(bookId).delete();

  await db.collection('audit_logs').add({
    type: 'DELETE_BOOK',
    bookId,
    adminUid: context.auth?.uid,
    ts: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { ok: true };
});
