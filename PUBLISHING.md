# pub.dev-এ publish করার নিয়ম (৪ ধাপ)

> এই ফাইল শুধু তোমার (maintainer-এর) জন্য। কোনো ধাপ বাদ দিও না, বিশেষ করে ধাপ ২ (`--dry-run`)।
> **publish করলে ওই version আর মোছা যায় না।** ভুল হলে নতুন version দিতে হয়।

## আগে জেনে নাও: আমি যা যা ঠিক করেছি

pub.dev প্রতিটি package-কে নম্বর দেয় (Pub points, সর্বোচ্চ ১৬০)। অডিট করে এগুলো পেয়েছি এবং ঠিক করেছি:

| সমস্যা | কী করেছি |
|---|---|
| `description` ১৮০ অক্ষরের বেশি ছিল, pub.dev কম নম্বর দেয় | ১৫৪ অক্ষরে ছোট করেছি |
| `example/` ফোল্ডার ছিল না, তাই pub.dev-এ **Example** tab ফাঁকা থাকত | `example/` app যোগ করেছি |
| `connectivity_plus: ^6.1.0` নতুন major (7.x) আটকে রাখত, "up-to-date dependencies"-এ নম্বর কাটত | `>=6.1.0 <8.0.0` করেছি (৬ ও ৭ দুটোই চলবে, **পরীক্ষা করা তোমার কাজ**, ধাপ ১) |
| `homepage` ও `repository` একই লিংক | `homepage` সরিয়েছি, `issue_tracker` ও `topics` যোগ করেছি |
| `flutter_lints` পুরনো | `^6.0.0` |
| `.pubignore` ছিল না, `.idea`, `*.iml`, `pubspec.lock`, `tool/` upload হয়ে যেত | `.pubignore` যোগ করেছি |
| install-এর কথা README-র ভেতরে ছড়ানো ছিল, আর README-তে `^3.8.1` লেখা ছিল (যা pub.dev-এ এখনো নেই) | সব install-এর কথা শুধু `INSTALL.md`-এ, README শুধু লিংক দেয় |
| Android release build-এ `INTERNET` permission না থাকলে সবসময় "offline" দেখাত | `INSTALL.md`-এ লেখা হয়েছে |
| LICENSE | হুবহু standard MIT (pub.dev এটা চিনে নেয়) |

**যা আমি করতে পারিনি:** এখানে Flutter চালানো যায় না, তাই `dart format`, `flutter analyze` আর `flutter pub publish --dry-run` আমি নিজে চালাইনি। নিচের ধাপ ১ ও ২ তোমাকেই চালাতে হবে।

---

## ধাপ ১ - package ঠিক আছে কি না যাচাই করো

package-এর root ফোল্ডারে (যেখানে `pubspec.yaml`) এই কমান্ডগুলো এক এক করে চালাও।

### ১.১ কোড সুন্দর করে সাজাও

```bash
dart format .
```

pub.dev দেখে কোড `dart format`-এর নিয়মে সাজানো কি না। না হলে নম্বর কাটে। আমার লেখা কোড হাতে সাজানো, তাই এটা **অবশ্যই** চালাও। এরপর `git diff` দেখলে অনেক লাইন বদলাতে দেখবে, এটা স্বাভাবিক।

### ১.২ analyze: কোনো সমস্যা থাকবে না

```bash
flutter pub get
flutter analyze
```

শেষে লেখা চাই: `No issues found!`
error বা warning এলে ঠিক না করে এগিও না। কিছু বুঝতে না পারলে output আমাকে পাঠাও।

### ১.৩ dependency নতুন কি না

```bash
flutter pub outdated
```

`Dependencies` অংশে প্রতিটি সারির **Resolvable** আর **Latest** কলাম একই হওয়া চাই।
`connectivity_plus` এখন ৭.x পর্যন্ত খোলা। তাই `flutter pub upgrade --major-versions` চালিয়ে আবার `flutter analyze` দাও। ৭.x-এ error এলে `pubspec.yaml`-এ `connectivity_plus: ^6.1.0` ফিরিয়ে দাও (শুধু একটু নম্বর কমবে, কিছু ভাঙবে না)।

### ১.৪ example চালিয়ে ফোনে দেখো

```bash
cd example
flutter create --platforms=android,ios,web .
flutter run
```

প্রতিটি tab একবার খুলে দেখো: Future, Stream, Status, Loader, Gallery, Network, Refresh। Wi-Fi বন্ধ করে `NetworkGuard` কাজ করছে কি না দেখো। ফিরে এসে `cd ..`।

### ১.৫ নাম খালি আছে কি না

ব্রাউজারে খোলো: `https://pub.dev/packages/state_view_kit`
"404 / not found" এলে নাম খালি, ভালো। কেউ নিয়ে থাকলে `pubspec.yaml`-এর `name` আর সব `package:state_view_kit/...` import বদলাতে হবে।

### ১.৬ শেষ চেকলিস্ট

- [ ] `pubspec.yaml`-এর `version` আর `CHANGELOG.md`-এর সবচেয়ে উপরের `## x.y.z` একই (এখন `3.8.2`)
- [ ] `LICENSE`, `README.md`, `CHANGELOG.md`, `example/lib/main.dart` আছে
- [ ] সব কিছু GitHub-এ commit ও push করা হয়েছে:

```bash
git add .
git commit -m "chore: prepare 3.8.2 for pub.dev"
git push
```

---

## ধাপ ২ - dry run (আসলে publish না করে পরীক্ষা)

```bash
flutter pub publish --dry-run
```

শেষে এটা চাই:

```
Package has 0 warnings.
```

### সাধারণ warning ও সমাধান

| Warning | সমাধান |
|---|---|
| `Your package has uncommitted changes` / git-এ modified | `git add . && git commit` করে আবার চালাও |
| `description is too short/long` | `pubspec.yaml`-এর description ৬০ থেকে ১৮০ অক্ষরের মধ্যে রাখো |
| `The package name ... already exists` | ধাপ ১.৫ দেখো, নাম বদলাও |
| `LICENSE` নিয়ে সমস্যা | `LICENSE` ফাইল হুবহু standard MIT লেখা থাকতে হবে, কিছু যোগ বা বদল কোরো না |
| `This package is larger than 10 MB` | `build/` বা বড় ফাইল `.pubignore`-এ দাও |
| `Packages with dependency on ... git` | `pubspec.yaml`-এ কোনো `git:` বা `path:` dependency রাখা যাবে না (package-এ নেই, শুধু `example/`-এ `path: ../` আছে, সেটা ঠিক) |

0 warnings না হওয়া পর্যন্ত ধাপ ৩-এ যেও না।

---

## ধাপ ৩ - সত্যিই publish করো

```bash
flutter pub publish
```

1. এটা জিজ্ঞেস করবে: `Do you want to publish state_view_kit 3.8.2 (y/N)?` লেখো `y`।
2. প্রথমবার একটা লিংক দেখাবে। ব্রাউজারে খুলে **Google account** দিয়ে login করো (এই account তোমার package-এর মালিক হবে, তাই যেটা সবসময় ব্যবহার করবে সেটা দিও)।
3. terminal-এ লেখা আসবে `Successfully uploaded` এবং package-এর লিংক।

**মনে রাখো:**
- publish করা version মোছা যায় না। ভুল ধরা পড়লে `3.8.3` দিয়ে ঠিক করে আবার publish করো।
- খুব বড় ভুল হলে pub.dev-এর package পাতার **Admin** tab থেকে ওই version "retract" করা যায় (publish-এর ৭ দিনের মধ্যে)।
- "Verified publisher" (যেমন `psbmlabs.dev`) নিজের domain ছাড়া হয় না। github.io দিয়ে হয় না। না হলেও package ঠিকই চলে, শুধু তোমার নামের পাশে নীল টিক থাকবে না।

---

## ধাপ ৪ - publish-এর পরে

### ৪.১ pub.dev-এ দেখে নাও

`https://pub.dev/packages/state_view_kit` খোলো (কয়েক মিনিট লাগতে পারে)। এই ৫টা tab থাকা চাই: **Readme, Changelog, Example, Installing, Versions**।
"Pub points" নম্বর আসতে প্রায় ১০ মিনিট লাগে। কম এলে **Scores** tab-এ কারণ লেখা থাকে, আমাকে পাঠালে ঠিক করে দেব।

### ৪.২ GitHub-এ tag দাও

```bash
git tag v3.8.2
git push origin v3.8.2
```

### ৪.৩ শুধু `INSTALL.md` বদলাও

এটাই একমাত্র ফাইল যেখানে install-এর কথা আছে। সম্পাদনা:

1. একদম উপরের `> **Maintainer note.** ...` অংশটা মুছে দাও।
2. "Option A - from pub.dev" এখনই সুপারিশ করা উপায়। তার নিচের `_(use this after the package is published)_` লেখাটা আর `> Not on pub.dev yet? Use Option B.` লাইন মুছে দাও।
3. "Option B - from GitHub" শিরোনাম বদলে `Option B - from GitHub (latest, unreleased code)` করো।
4. `^3.8.2` লেখা জায়গাগুলো নতুন version-এ বদলাও।

README বা অন্য কোনো ফাইল ছুঁতে হবে না।

### ৪.৪ (ঐচ্ছিক, কিন্তু ভালো) screenshot GIF

pub.dev-এর পাতায় সব loader-এর GIF দেখাতে:

```bash
powershell -ExecutionPolicy Bypass -File tool/make_gif.ps1   # doc/loaders.gif তৈরি হবে
```

তারপর `pubspec.yaml`-এ `# screenshots:` অংশের `#` তুলে দাও, GIF ৪ MB-এর কম রাখো, version `3.8.3` করো, `CHANGELOG.md`-এ এক লাইন লেখো, তারপর আবার ধাপ ১.১ থেকে ৩ চালাও।

### ৪.৫ পরের version কীভাবে দেবে (প্রতিবার)

1. কোড বদলাও।
2. `pubspec.yaml`-এর `version` বাড়াও:
   - ছোট ভুল ঠিক = `3.8.3` (patch)
   - নতুন feature, কিছু ভাঙে না = `3.9.0` (minor)
   - পুরনো কোড ভাঙে = `4.0.0` (major)
3. `CHANGELOG.md`-এর উপরে নতুন `## x.y.z` অংশ লেখো।
4. `INSTALL.md`-এর version লেখা বদলাও।
5. ধাপ ১.১, ১.২, ২, ৩, ৪.২ আবার চালাও।
