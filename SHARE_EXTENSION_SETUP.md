# Share Extension Setup Guide

To enable sharing content (like screenshots) to the Journal app, you need to set up a Share Extension in Xcode.

## Steps to Add Share Extension:

1. **Add Share Extension Target:**
   - In Xcode, go to File → New → Target
   - Select "Share Extension" under iOS
   - Name it "JournalShareExtension"
   - Set the bundle identifier to: `com.dallinskinner.Journal.JournalShareExtension`
   - Make sure "Embed in Application" is checked

2. **Configure App Groups:**
   - Select the main Journal app target → Signing & Capabilities
   - Click "+ Capability" → Add "App Groups"
   - Add group: `group.com.dallinskinner.Journal`
   - Repeat for the Share Extension target (add the same App Group)

3. **Replace Share Extension Files:**
   - Delete the auto-generated `ShareViewController.swift` in the Share Extension target
   - Add the `ShareViewController.swift` file from `JournalShareExtension/` folder to the Share Extension target

4. **Configure Info.plist for Share Extension:**
   - In the Share Extension target, edit the Info.plist (or add to the target's build settings):
   - Add `NSExtensionActivationRule` with value:
     ```xml
     <key>NSExtensionActivationRule</key>
     <dict>
         <key>NSExtensionActivationSupportsImageWithMaxCount</key>
         <integer>10</integer>
         <key>NSExtensionActivationSupportsWebURLWithMaxCount</key>
         <integer>1</integer>
         <key>NSExtensionActivationSupportsText</key>
         <true/>
     </dict>
     ```

5. **Share Data Models:**
   - In the Share Extension target's build settings, make sure it can access the main app's models
   - You may need to add the Post model files to both targets, or create a shared framework
   - For simplicity, copy the necessary model files to the Share Extension target

6. **Build and Run:**
   - Build both targets
   - Run the app on a device
   - Share a screenshot or image from Photos/Safari
   - You should see "Journal" in the share sheet

## Note:
The Share Extension uses App Groups to communicate with the main app. Make sure both targets have the same App Group identifier enabled in their capabilities.
