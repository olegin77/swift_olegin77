# Adding Files to Xcode Project

All Swift files have been copied to your project directory. Now you need to add them to the Xcode project so they can be compiled.

## Steps to Add Files in Xcode

### 1. Open Your Project
- Open `tezco_ios.xcodeproj` in Xcode

### 2. Add Files to Project

**Option A: Add All Files at Once (Recommended)**

1. In Xcode, right-click on the **`tezco_ios`** folder (the blue folder icon) in the Project Navigator
2. Select **"Add Files to 'tezco_ios'..."**
3. Navigate to `/Users/samaraxanov/Projects/tezco_ios/tezco_ios/`
4. Select these folders:
   - `Core/` (entire folder)
   - `Features/` (entire folder)
   - `Components/` (entire folder)
   - `Styles/` (entire folder)
5. **IMPORTANT**: Make sure these options are set:
   - ✅ **"Copy items if needed"** - **UNCHECKED** (files are already there)
   - ✅ **"Create groups"** - **SELECTED**
   - ✅ **"Add to targets: tezco_ios"** - **CHECKED**
6. Click **"Add"**

**Option B: Add Folders One by One**

If Option A doesn't work, add each folder separately:

1. Right-click on `tezco_ios` folder in Project Navigator
2. Select "Add Files to 'tezco_ios'..."
3. Select one folder (e.g., `Core/`)
4. Make sure:
   - ✅ "Create groups" is selected
   - ✅ "Add to targets: tezco_ios" is checked
   - ❌ "Copy items if needed" is UNCHECKED
5. Click "Add"
6. Repeat for `Features/`, `Components/`, and `Styles/`

### 3. Verify Files Are Added

After adding, you should see this structure in Xcode:

```
tezco_ios
├── Assets.xcassets
├── Core
│   ├── Models
│   │   ├── AccountModels.swift
│   │   ├── AuthModels.swift
│   │   ├── DepositModels.swift
│   │   └── UserModels.swift
│   ├── Network
│   │   ├── APIClient.swift
│   │   ├── APIConfig.swift
│   │   └── APIError.swift
│   ├── Services
│   │   ├── AccountService.swift
│   │   ├── AuthService.swift
│   │   ├── DepositService.swift
│   │   └── UserService.swift
│   ├── State
│   │   └── AppState.swift
│   ├── Storage
│   │   ├── StorageKeys.swift
│   │   └── StorageService.swift
│   └── Utilities
│       └── Localization.swift
├── Features
│   ├── Auth
│   │   ├── LanguageSelectionScreenView.swift
│   │   ├── LoginScreenView.swift
│   │   ├── OnboardingScreenView.swift
│   │   ├── OTPScreenView.swift
│   │   ├── PasswordScreenView.swift
│   │   ├── PinCodeScreenView.swift
│   │   └── SplashScreenView.swift
│   ├── Home
│   │   └── HomeScreenView.swift
│   └── KYC
│       └── PersonalDataScreenView.swift
├── Components
│   └── Buttons
│       └── GradientButton.swift
├── Styles
│   └── Colors.swift
├── ContentView.swift
└── tezco_iosApp.swift
```

### 4. Configure Project Settings

1. Select the **project** (blue icon at top) in Project Navigator
2. Select the **"tezco_ios"** target
3. Go to **"General"** tab:
   - Set **iOS Deployment Target** to **16.0** or higher
4. Go to **"Info"** tab:
   - Add to **Info.plist** (or create one):
     ```xml
     <key>NSAppTransportSecurity</key>
     <dict>
         <key>NSAllowsArbitraryLoads</key>
         <true/>
     </dict>
     ```

### 5. Build the Project

1. Press **⌘B** (or Product → Build)
2. Fix any errors that appear

### Common Issues & Fixes

**Issue: "Cannot find type 'X' in scope"**
- **Fix**: Make sure all files are added to the target. Select the file, go to File Inspector (right panel), and check "tezco_ios" under "Target Membership"

**Issue: "No such module 'UIKit'"**
- **Fix**: Make sure you're importing UIKit where needed. Some files might need `import UIKit` at the top

**Issue: Build errors about missing types**
- **Fix**: Clean build folder (⌘⇧K) and rebuild (⌘B)

**Issue: Files not showing in Project Navigator**
- **Fix**: Make sure you selected "Create groups" not "Create folder references" when adding files

### 6. Test the App

1. Select a simulator (e.g., iPhone 15)
2. Press **⌘R** to run
3. The app should start with the Splash screen

## Next Steps

After successfully building:
1. Add localization files (ru, en, uz)
2. Add fonts (Urbanist) if you have them
3. Add assets (icons, images)
4. Test the authentication flow

## Need Help?

If you encounter any build errors, check:
- All files are added to the target
- No missing imports
- Deployment target is set correctly
- Info.plist has network security settings
