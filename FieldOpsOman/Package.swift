// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FieldOpsOman",
    defaultLocalization: "ar",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .iOSApplication(
            name: "FieldOps Oman",
            targets: ["App"],
            bundleIdentifier: "com.example.fieldopsoman",
            teamIdentifier: "ABCDE12345",
            displayVersion: "1.0.0",
            bundleVersion: "1",
            appIcon: .asset("AppIcon"),
            accentColor: .asset("AccentColor"),
            supportedDeviceFamilies: [.phone, .pad],
            supportedInterfaceOrientations: [.portrait, .landscapeLeft, .landscapeRight],
            capabilities: [
                .photoLibrary(purposeString: "نحتاج للوصول إلى الصور لإضافة صور قبل/بعد للأعمال."),
                .faceID()
            ],
            infoPlist: .extendingDefault(with: [
                "CFBundleDevelopmentRegion": .string("ar"),
                "CFBundleDisplayName": .string("FieldOps Oman"),
                "UIApplicationSupportsShakeToEdit": .boolean(false),
                "NSCameraUsageDescription": .string("نحتاج استخدام الكاميرا لالتقاط صور قبل/بعد للأعمال."),
                "NSPhotoLibraryAddUsageDescription": .string("نحتاج إضافة الصور إلى الألبوم لحفظ التقارير."),
                "UIUserInterfaceStyle": .string("Light")
            ])
        )
    ],
    dependencies: [
        // No external deps; using SwiftUI, Charts, CoreData, PDFKit, Photos
    ],
    targets: [
        .target(
            name: "App",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "AppTests",
            dependencies: ["App"]
        ),
        .testTarget(
            name: "AppUITests",
            dependencies: ["App"]
        )
    ]
)
