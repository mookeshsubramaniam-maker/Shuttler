# ShuttlePro v0.6 Android test project
This wraps the existing v0.5 HTML/JS app in Android WebView. No APK has been compiled yet.

## Free cloud build from iPad
1. Create a GitHub account and a new repository. A public repository uses free standard GitHub Actions runners but exposes source; a private repository has usage limits. Never upload secrets or real player data.
2. Extract the ZIP and upload the project contents at the repository root, preserving folders, including .github/workflows/android.yml. If Files or GitHub hides the .github folder, create that workflow file manually via Add file > Create new file and paste its contents from the separate workflow text provided.
3. Open Actions > Build Android test APK > Run workflow. If needed enable Actions first.
4. After a successful run, download the artifact, extract app-debug.apk and transfer to Android. Allow installation from the chosen file manager temporarily, then disable that permission again. Only install your own build.
5. Test offline tournaments, language switching, persistence after restart, and score calculations. Cloud needs Supabase configuration and separate security testing.

Limitations: WebView wrapper, not React Native. Cloud email confirmation redirects, file backup/import, clipboard and online sync require Android integration testing; file picker/download not implemented in wrapper. No production signing, Play Store AAB, launcher artwork, or release compliance verification. Debug signing is not suitable for Play release. SDK target 35 is for testing; verify current Play requirements before release. Package ID provisional. Local browser data does not automatically migrate to Android.
