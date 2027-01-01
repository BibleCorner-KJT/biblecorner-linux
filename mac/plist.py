# Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
import plistlib, sys
v, out = sys.argv[1:]
WHY = 'To show the Orthodox churches near you. Only when you ask for it.'
plistlib.dump({'CFBundleName': 'KJT Bible Corner', 'CFBundleDisplayName': 'KJT Bible Corner', 'CFBundleIdentifier': 'today.knowingjesus.KJT', 'CFBundleExecutable': 'KJT Bible Corner',
    'CFBundlePackageType': 'APPL', 'CFBundleSignature': '????', 'CFBundleInfoDictionaryVersion': '6.0', 'CFBundleShortVersionString': v, 'CFBundleVersion': v, 'CFBundleIconFile': 'app.icns',
    'CFBundleDevelopmentRegion': 'en', 'CFBundleAllowMixedLocalizations': True,
    'LSMinimumSystemVersion': '12.0', 'LSApplicationCategoryType': 'public.app-category.reference', 'NSHighResolutionCapable': True, 'NSPrincipalClass': 'NSApplication', 'NSSupportsAutomaticGraphicsSwitching': True,
    'LSArchitecturePriority': ['arm64', 'x86_64'], 'NSHumanReadableCopyright': '© 2026 The KJT team, Knowing Jesus Today',
    'NSLocationWhenInUseUsageDescription': WHY, 'NSLocationUsageDescription': WHY}, open(out, 'wb'))
