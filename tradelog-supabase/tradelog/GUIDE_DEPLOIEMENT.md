# 🚀 Guide de déploiement — TradeLog sur Supabase + Vercel

Temps estimé : **30 à 45 minutes**. Aucune connaissance en développement requise.

---

## ÉTAPE 1 — Créer ton projet Supabase (base de données + auth)

1. Va sur **https://supabase.com** et clique **Start your project**
2. Crée un compte gratuit (email ou GitHub)
3. Clique **New project**
   - Choisis une organisation (ou crée-en une)
   - **Name** : `tradelog`
   - **Database password** : génère un mot de passe fort et note-le
   - **Region** : choisis le plus proche de toi (ex: `West EU (Ireland)`)
4. Attends ~2 minutes que le projet se crée

---

## ÉTAPE 2 — Créer les tables (schéma SQL)

1. Dans ton dashboard Supabase, va dans **SQL Editor** (barre gauche)
2. Clique **New query**
3. Copie **tout le contenu** du fichier `supabase_schema.sql`
4. Colle-le dans l'éditeur
5. Clique **Run** (▶)
6. Tu dois voir : `Success. No rows returned`

> ✅ Cela crée les tables `accounts`, `trades`, `signals`, `journal`, `objectives`
> avec Row Level Security activé — chaque utilisateur ne voit que ses propres données.

---

## ÉTAPE 3 — Activer l'authentification email

1. Dans Supabase, va dans **Authentication** → **Providers**
2. **Email** est déjà activé par défaut ✓
3. *(Optionnel)* Va dans **Authentication** → **Email Templates** pour personnaliser les emails de confirmation
4. *(Optionnel)* Dans **Authentication** → **URL Configuration**, ajoute l'URL de ton site Vercel une fois déployé

---

## ÉTAPE 4 — Récupérer tes clés Supabase

1. Dans Supabase, va dans **Settings** (⚙️) → **API**
2. Note ces deux valeurs :
   - **Project URL** : ressemble à `https://abcdefgh.supabase.co`
   - **anon / public key** : une longue chaîne commençant par `eyJ...`

---

## ÉTAPE 5 — Configurer les fichiers avec tes clés

Ouvre les fichiers `auth.html` et `index.html` avec un éditeur de texte.

Dans **chacun des deux fichiers**, trouve ces deux lignes (vers le bas, dans la balise `<script>`) :

```javascript
const SUPABASE_URL  = 'REMPLACE_PAR_TON_URL_SUPABASE';
const SUPABASE_ANON = 'REMPLACE_PAR_TA_CLE_ANON_SUPABASE';
```

Remplace les valeurs entre guillemets par tes vraies clés, par exemple :

```javascript
const SUPABASE_URL  = 'https://abcdefgh.supabase.co';
const SUPABASE_ANON = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
```

> ⚠️ Fais bien cette modification dans les **deux fichiers** : `auth.html` ET `index.html`

---

## ÉTAPE 6 — Mettre les fichiers sur GitHub

1. Va sur **https://github.com** et crée un compte si besoin
2. Clique **New repository** (bouton vert)
   - **Repository name** : `tradelog`
   - Laisse en **Public** (Vercel en a besoin pour le plan gratuit)
   - Clique **Create repository**
3. Sur la page du repo vide, clique **uploading an existing file**
4. Glisse-dépose les 3 fichiers : `index.html`, `auth.html`, `supabase_schema.sql`
5. Clique **Commit changes**

---

## ÉTAPE 7 — Déployer sur Vercel

1. Va sur **https://vercel.com** et crée un compte (connecte-toi avec GitHub)
2. Clique **Add New Project**
3. Clique **Import** sur ton repo `tradelog`
4. Configuration :
   - **Framework Preset** : `Other`
   - Laisse tout le reste par défaut
5. Clique **Deploy**
6. Attends ~1 minute ⏳

Vercel te donne une URL du type : `https://tradelog-xxx.vercel.app`

---

## ÉTAPE 8 — Configurer l'URL de redirection dans Supabase

1. Dans Supabase → **Authentication** → **URL Configuration**
2. **Site URL** : mets ton URL Vercel, ex: `https://tradelog-xxx.vercel.app`
3. **Redirect URLs** : ajoute `https://tradelog-xxx.vercel.app/index.html`
4. Clique **Save**

---

## ÉTAPE 9 — Tester ton site

1. Va sur `https://tradelog-xxx.vercel.app/auth.html`
2. Crée un compte avec ton email
3. Vérifie ta boîte email et clique le lien de confirmation Supabase
4. Connecte-toi → tu arrives sur le dashboard TradeLog
5. 🎉 Ton site est en ligne !

---

## Structure des fichiers

```
tradelog/
├── index.html          ← Application principale (dashboard, trades, etc.)
├── auth.html           ← Page de connexion / inscription
└── supabase_schema.sql ← Schéma à exécuter une seule fois dans Supabase
```

---

## Domaine personnalisé (optionnel)

Si tu veux une URL comme `tradelog.com` au lieu de `tradelog-xxx.vercel.app` :

1. Dans Vercel → ton projet → **Settings** → **Domains**
2. Ajoute ton domaine
3. Suis les instructions DNS de Vercel

---

## Résolution des problèmes courants

| Problème | Solution |
|----------|----------|
| Page blanche après connexion | Vérifie que les clés Supabase sont correctes dans `index.html` |
| Email de confirmation pas reçu | Vérifie les spams, ou désactive la confirmation dans Supabase Auth → Settings |
| Erreur 404 sur `/index.html` | Vérifie que `index.html` est bien à la racine du repo GitHub |
| "Invalid API key" | Copie la clé `anon` et non la clé `service_role` |

---

## Sécurité — Notes importantes

- La clé `anon` dans le code est **normale et prévue** pour être publique — Supabase utilise le Row Level Security pour protéger les données
- Ne mets **jamais** la clé `service_role` dans le code frontend
- Chaque utilisateur inscrit ne voit **que ses propres données** grâce aux politiques RLS

---

*TradeLog v3.0 — Supabase + Vercel*
