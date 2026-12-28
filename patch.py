p='android/app/src/main/AndroidManifest.xml'
s=open(p).read()
perm=''.join(f'<uses-permission android:name="android.permission.{n}"/>\n' for n in ['POST_NOTIFICATIONS','SCHEDULE_EXACT_ALARM','RECEIVE_BOOT_COMPLETED','VIBRATE'])
P='com.dexterous.flutterlocalnotifications.'
rec=''.join(f'<receiver android:exported="false" android:name="{P}{n}"/>\n' for n in ['ScheduledNotificationReceiver','ActionBroadcastReceiver'])
rec+=f'<receiver android:exported="false" android:name="{P}ScheduledNotificationBootReceiver"><intent-filter><action android:name="android.intent.action.BOOT_COMPLETED"/><action android:name="android.intent.action.MY_PACKAGE_REPLACED"/></intent-filter></receiver>\n'
s=s.replace('<application',perm+'<application',1).replace('</application>',rec+'</application>')
s=s.replace('android:label="dayora"','android:label="Whilora"')
open(p,'w').write(s)
open('android/app/build.gradle.kts','a').write('''
android { compileOptions { isCoreLibraryDesugaringEnabled = true } }
dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }
''')
open('android/app/proguard-rules.pro','w').write('''-keepattributes Signature
-keep class com.dexterous.** { *; }
-keep class * extends com.google.gson.reflect.TypeToken
''')
