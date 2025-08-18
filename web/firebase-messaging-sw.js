/* // This script runs in the background
// Give the service worker access to the Firebase Messaging SDK.
importScripts('https://www.gstatic.com/firebasejs/9.22.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.22.0/firebase-messaging-compat.js');

// Initialize the Firebase app in the service worker with your project's config
const firebaseConfig = {
  apiKey: "AIzaSyBUXJA6aQmtzyKXC91l2B0wPyF0ONqJ_Hk",
  authDomain: "bioterms-9a26c.firebaseapp.com",
  projectId: "bioterms-9a26c",
  storageBucket: "bioterms-9a26c.firebasestorage.app",
  messagingSenderId: "581016851079",
  appId: "1:581016851079:web:6873bafe5231837aebde22",
  measurementId: "G-PLYTNHZCKX"
};

firebase.initializeApp(firebaseConfig);

// Retrieve an instance of Firebase Messaging so that it can handle background messages.
const messaging = firebase.messaging();

// If you want to handle notifications whilst the app is in the background or terminated,
// you can do so here.
messaging.onBackgroundMessage(function(payload) {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  // Customize notification here
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/favicon.png' // You can change this to your app's icon
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
}); */