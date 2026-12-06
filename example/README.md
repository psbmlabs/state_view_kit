# state_view_kit example

A demo with a tab for every feature:
`StateView` (Future / Stream / status), loaders, the 109-spinner gallery,
`NetworkGuard` and `PullToRefresh`.

## Run it

```bash
cd example
flutter create --platforms=android,ios,web .   # one time: creates the platform folders
flutter run
```

`flutter create` keeps the existing `lib/main.dart`. On Android release builds
add the `INTERNET` permission (see ../INSTALL.md).

Open `lib/main.dart`: every line that uses the package is marked with
`<== PACKAGE`, and the file is split into sections (search for `>>>`).
