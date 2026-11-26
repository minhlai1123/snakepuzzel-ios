import os
import sys

def main():
    repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    xcodeproj_dir = os.path.join(repo_root, "SnakePuzzle3D.xcodeproj")
    xcshareddata_dir = os.path.join(xcodeproj_dir, "xcshareddata", "xcschemes")
    xcworkspace_dir = os.path.join(xcodeproj_dir, "project.xcworkspace")

    os.makedirs(xcshareddata_dir, exist_ok=True)
    os.makedirs(xcworkspace_dir, exist_ok=True)

    app_sources = [
        ("SnakePuzzleApp.swift", "App/SnakePuzzleApp.swift"),
        ("SoundManager.swift", "App/Audio/SoundManager.swift"),
        ("ConfettiView.swift", "App/Views/ConfettiView.swift"),
        ("LevelSelectModal.swift", "App/Views/LevelSelectModal.swift"),
        ("TimeUpModal.swift", "App/Views/TimeUpModal.swift"),
        ("VictoryModal.swift", "App/Views/VictoryModal.swift"),
        ("BoardEntities.swift", "Gameplay/Domain/BoardEntities.swift"),
        ("BoardState.swift", "Gameplay/Domain/BoardState.swift"),
        ("CampaignProgressManager.swift", "Gameplay/Domain/CampaignProgressManager.swift"),
        ("GridDirection.swift", "Gameplay/Domain/GridDirection.swift"),
        ("GridPosition.swift", "Gameplay/Domain/GridPosition.swift"),
        ("LevelDefinition.swift", "Gameplay/Domain/LevelDefinition.swift"),
        ("LevelLoader.swift", "Gameplay/Domain/LevelLoader.swift"),
        ("Snake.swift", "Gameplay/Domain/Snake.swift"),
        ("MovementStrategy.swift", "Gameplay/Movement/MovementStrategy.swift"),
        ("LevelSolver.swift", "Gameplay/Validation/LevelSolver.swift"),
        ("LevelValidator.swift", "Gameplay/Validation/LevelValidator.swift"),
        ("RealityKitRenderer.swift", "Rendering/RealityKitRenderer.swift"),
    ]

    test_sources = [
        ("SnakeDomainTests.swift", "Tests/SnakeDomainTests.swift"),
    ]

    resource_files = [
        ("levels_manifest.json", "Resources/Levels/levels_manifest.json"),
    ]
    for i in range(1, 21):
        resource_files.append((f"level_{i:03d}.json", f"Resources/Levels/level_{i:03d}.json"))

    info_plist = ("Info.plist", "Resources/Info.plist")

    # IDs assignment
    # App sources: AA00000001.. / BB00000001..
    # Resources: AA00000100.. / BB00000100..
    # Test sources: AA00000200.. / BB00000200..
    # Info.plist: BB00000300

    build_files = []
    file_refs = []
    sources_entries = []
    resource_entries = []
    test_sources_entries = []

    file_ref_map = {}

    idx = 1
    for name, path in app_sources:
        bf_id = f"AA{idx:08X}"
        fr_id = f"BB{idx:08X}"
        file_ref_map[path] = fr_id
        build_files.append(f"\t\t{bf_id} /* {name} in Sources */ = {{isa = PBXBuildFile; fileRef = {fr_id} /* {name} */; }};")
        file_refs.append(f"\t\t{fr_id} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = \"{path}\"; sourceTree = \"<group>\"; }};")
        sources_entries.append(f"\t\t\t\t{bf_id} /* {name} in Sources */,")
        idx += 1

    idx = 0x100
    for name, path in resource_files:
        bf_id = f"AA{idx:08X}"
        fr_id = f"BB{idx:08X}"
        file_ref_map[path] = fr_id
        build_files.append(f"\t\t{bf_id} /* {name} in Resources */ = {{isa = PBXBuildFile; fileRef = {fr_id} /* {name} */; }};")
        file_refs.append(f"\t\t{fr_id} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = text.json; path = \"{path}\"; sourceTree = \"<group>\"; }};")
        resource_entries.append(f"\t\t\t\t{bf_id} /* {name} in Resources */,")
        idx += 1

    idx = 0x200
    for name, path in test_sources:
        bf_id = f"AA{idx:08X}"
        fr_id = f"BB{idx:08X}"
        file_ref_map[path] = fr_id
        build_files.append(f"\t\t{bf_id} /* {name} in Sources */ = {{isa = PBXBuildFile; fileRef = {fr_id} /* {name} */; }};")
        file_refs.append(f"\t\t{fr_id} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = \"{path}\"; sourceTree = \"<group>\"; }};")
        test_sources_entries.append(f"\t\t\t\t{bf_id} /* {name} in Sources */,")
        idx += 1

    # Products & Info.plist
    app_product_id = "BB00000000"
    test_product_id = "BB00000099"
    plist_id = "BB00000300"
    file_refs.append(f"\t\t{app_product_id} /* SnakePuzzle3D.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = SnakePuzzle3D.app; sourceTree = BUILT_PRODUCTS_DIR; }};")
    file_refs.append(f"\t\t{test_product_id} /* SnakePuzzle3DTests.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = SnakePuzzle3DTests.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};")
    file_refs.append(f"\t\t{plist_id} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Resources/Info.plist; sourceTree = \"<group>\"; }};")

    # Groups
    app_files_refs = "\n".join([f"\t\t\t\t{file_ref_map[p]} /* {n} */," for n, p in app_sources if p.startswith("App/") and "/" not in p[4:]])
    audio_files_refs = "\n".join([f"\t\t\t\t{file_ref_map[p]} /* {n} */," for n, p in app_sources if p.startswith("App/Audio/")])
    views_files_refs = "\n".join([f"\t\t\t\t{file_ref_map[p]} /* {n} */," for n, p in app_sources if p.startswith("App/Views/")])

    domain_files_refs = "\n".join([f"\t\t\t\t{file_ref_map[p]} /* {n} */," for n, p in app_sources if p.startswith("Gameplay/Domain/")])
    movement_files_refs = "\n".join([f"\t\t\t\t{file_ref_map[p]} /* {n} */," for n, p in app_sources if p.startswith("Gameplay/Movement/")])
    validation_files_refs = "\n".join([f"\t\t\t\t{file_ref_map[p]} /* {n} */," for n, p in app_sources if p.startswith("Gameplay/Validation/")])

    rendering_files_refs = "\n".join([f"\t\t\t\t{file_ref_map[p]} /* {n} */," for n, p in app_sources if p.startswith("Rendering/")])
    levels_files_refs = "\n".join([f"\t\t\t\t{file_ref_map[p]} /* {n} */," for n, p in resource_files])
    tests_files_refs = "\n".join([f"\t\t\t\t{file_ref_map[p]} /* {n} */," for n, p in test_sources])

    pbxproj = f"""// !$*UTF8*$!
{{
	archiveVersion = 1;
	classes = {{
	}};
	objectVersion = 56;
	objects = {{

/* Begin PBXBuildFile section */
{chr(10).join(build_files)}
/* End PBXBuildFile section */

/* Begin PBXContainerItemProxy section */
		KK000001 /* PBXContainerItemProxy */ = {{
			isa = PBXContainerItemProxy;
			containerPortal = DD000001 /* Project object */;
			proxyType = 1;
			remoteGlobalIDString = FF000001;
			remoteInfo = SnakePuzzle3D;
		}};
/* End PBXContainerItemProxy section */

/* Begin PBXFileReference section */
{chr(10).join(file_refs)}
/* End PBXFileReference section */

/* Begin PBXFrameworksBuildPhase section */
		HH000002 /* Frameworks */ = {{
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		HH000005 /* Frameworks */ = {{
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
		EE000001 = {{
			isa = PBXGroup;
			children = (
				EE000002 /* App */,
				EE000005 /* Gameplay */,
				EE000009 /* Rendering */,
				EE000010 /* Resources */,
				EE000012 /* Tests */,
				EE000013 /* Products */,
			);
			sourceTree = "<group>";
		}};
		EE000002 /* App */ = {{
			isa = PBXGroup;
			children = (
{app_files_refs}
				EE000003 /* Audio */,
				EE000004 /* Views */,
			);
			name = App;
			sourceTree = "<group>";
		}};
		EE000003 /* Audio */ = {{
			isa = PBXGroup;
			children = (
{audio_files_refs}
			);
			name = Audio;
			sourceTree = "<group>";
		}};
		EE000004 /* Views */ = {{
			isa = PBXGroup;
			children = (
{views_files_refs}
			);
			name = Views;
			sourceTree = "<group>";
		}};
		EE000005 /* Gameplay */ = {{
			isa = PBXGroup;
			children = (
				EE000006 /* Domain */,
				EE000007 /* Movement */,
				EE000008 /* Validation */,
			);
			name = Gameplay;
			sourceTree = "<group>";
		}};
		EE000006 /* Domain */ = {{
			isa = PBXGroup;
			children = (
{domain_files_refs}
			);
			name = Domain;
			sourceTree = "<group>";
		}};
		EE000007 /* Movement */ = {{
			isa = PBXGroup;
			children = (
{movement_files_refs}
			);
			name = Movement;
			sourceTree = "<group>";
		}};
		EE000008 /* Validation */ = {{
			isa = PBXGroup;
			children = (
{validation_files_refs}
			);
			name = Validation;
			sourceTree = "<group>";
		}};
		EE000009 /* Rendering */ = {{
			isa = PBXGroup;
			children = (
{rendering_files_refs}
			);
			name = Rendering;
			sourceTree = "<group>";
		}};
		EE000010 /* Resources */ = {{
			isa = PBXGroup;
			children = (
				{plist_id} /* Info.plist */,
				EE000011 /* Levels */,
			);
			name = Resources;
			sourceTree = "<group>";
		}};
		EE000011 /* Levels */ = {{
			isa = PBXGroup;
			children = (
{levels_files_refs}
			);
			name = Levels;
			sourceTree = "<group>";
		}};
		EE000012 /* Tests */ = {{
			isa = PBXGroup;
			children = (
{tests_files_refs}
			);
			name = Tests;
			sourceTree = "<group>";
		}};
		EE000013 /* Products */ = {{
			isa = PBXGroup;
			children = (
				{app_product_id} /* SnakePuzzle3D.app */,
				{test_product_id} /* SnakePuzzle3DTests.xctest */,
			);
			name = Products;
			sourceTree = "<group>";
		}};
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
		FF000001 /* SnakePuzzle3D */ = {{
			isa = PBXNativeTarget;
			buildConfigurationList = GG000001 /* Build configuration list for PBXNativeTarget "SnakePuzzle3D" */;
			buildPhases = (
				HH000001 /* Sources */,
				HH000002 /* Frameworks */,
				HH000003 /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			name = SnakePuzzle3D;
			productName = SnakePuzzle3D;
			productReference = {app_product_id} /* SnakePuzzle3D.app */;
			productType = "com.apple.product-type.application";
		}};
		FF000002 /* SnakePuzzle3DTests */ = {{
			isa = PBXNativeTarget;
			buildConfigurationList = GG000002 /* Build configuration list for PBXNativeTarget "SnakePuzzle3DTests" */;
			buildPhases = (
				HH000004 /* Sources */,
				HH000005 /* Frameworks */,
				HH000006 /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
				JJ000001 /* PBXTargetDependency */,
			);
			name = SnakePuzzle3DTests;
			productName = SnakePuzzle3DTests;
			productReference = {test_product_id} /* SnakePuzzle3DTests.xctest */;
			productType = "com.apple.product-type.bundle.unit-test";
		}};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
		DD000001 /* Project object */ = {{
			isa = PBXProject;
			attributes = {{
				BuildIndependentTargetsInParallel = 1;
				LastUpgradeCheck = 1530;
				TargetAttributes = {{
					FF000001 = {{
						CreatedOnToolsVersion = 15.3;
					}};
					FF000002 = {{
						CreatedOnToolsVersion = 15.3;
						TestTargetID = FF000001;
					}};
				}};
			}};
			buildConfigurationList = GG000000 /* Build configuration list for PBXProject "SnakePuzzle3D" */;
			compatibilityVersion = "Xcode 14.0";
			developmentRegion = en;
			hasScannedForEncodings = 0;
			knownRegions = (
				en,
				Base,
			);
			mainGroup = EE000001;
			productRefGroup = EE000013 /* Products */;
			projectDirPath = "";
			projectRoot = "";
			targets = (
				FF000001 /* SnakePuzzle3D */,
				FF000002 /* SnakePuzzle3DTests */,
			);
		}};
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
		HH000003 /* Resources */ = {{
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
{chr(10).join(resource_entries)}
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		HH000006 /* Resources */ = {{
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXResourcesBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
		HH000001 /* Sources */ = {{
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
{chr(10).join(sources_entries)}
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		HH000004 /* Sources */ = {{
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
{chr(10).join(test_sources_entries)}
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXSourcesBuildPhase section */

/* Begin PBXTargetDependency section */
		JJ000001 /* PBXTargetDependency */ = {{
			isa = PBXTargetDependency;
			target = FF000001 /* SnakePuzzle3D */;
			targetProxy = KK000001 /* PBXContainerItemProxy */;
		}};
/* End PBXTargetDependency section */

/* Begin XCBuildConfiguration section */
		LL000001 /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ANALYZER_NONNULL = YES;
				COPY_PHASE_STRIP = NO;
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				ENABLE_TESTABILITY = YES;
				GCC_DYNAMIC_NO_PIC = NO;
				GCC_OPTIMIZATION_LEVEL = 0;
				IPHONEOS_DEPLOYMENT_TARGET = 16.0;
				MTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;
				ONLY_ACTIVE_ARCH = YES;
				SDKROOT = iphoneos;
				SWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;
				SWIFT_OPTIMIZATION_LEVEL = "-Onone";
				SWIFT_VERSION = 5.10;
			}};
			name = Debug;
		}};
		LL000002 /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ANALYZER_NONNULL = YES;
				COPY_PHASE_STRIP = NO;
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				IPHONEOS_DEPLOYMENT_TARGET = 16.0;
				MTL_ENABLE_DEBUG_INFO = NO;
				SDKROOT = iphoneos;
				SWIFT_COMPILATION_MODE = wholemodule;
				SWIFT_OPTIMIZATION_LEVEL = "-O";
				SWIFT_VERSION = 5.10;
			}};
			name = Release;
		}};
		LL000003 /* Debug App */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				CODE_SIGN_STYLE = Automatic;
				INFOPLIST_FILE = Resources/Info.plist;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
				);
				PRODUCT_BUNDLE_IDENTIFIER = com.antigravity.snakepuzzle3d;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
				SUPPORTS_MACCATALYST = NO;
				SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD = NO;
				TARGETED_DEVICE_FAMILY = "1,2";
			}};
			name = Debug;
		}};
		LL000004 /* Release App */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				CODE_SIGN_STYLE = Automatic;
				INFOPLIST_FILE = Resources/Info.plist;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
				);
				PRODUCT_BUNDLE_IDENTIFIER = com.antigravity.snakepuzzle3d;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
				SUPPORTS_MACCATALYST = NO;
				SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD = NO;
				TARGETED_DEVICE_FAMILY = "1,2";
			}};
			name = Release;
		}};
		LL000005 /* Debug Tests */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				BUNDLE_LOADER = "$(TEST_HOST)";
				CODE_SIGN_STYLE = Automatic;
				PRODUCT_BUNDLE_IDENTIFIER = com.antigravity.snakepuzzle3d.tests;
				PRODUCT_NAME = "$(TARGET_NAME)";
				TEST_HOST = "$(BUILT_PRODUCTS_DIR)/SnakePuzzle3D.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/SnakePuzzle3D";
			}};
			name = Debug;
		}};
		LL000006 /* Release Tests */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				BUNDLE_LOADER = "$(TEST_HOST)";
				CODE_SIGN_STYLE = Automatic;
				PRODUCT_BUNDLE_IDENTIFIER = com.antigravity.snakepuzzle3d.tests;
				PRODUCT_NAME = "$(TARGET_NAME)";
				TEST_HOST = "$(BUILT_PRODUCTS_DIR)/SnakePuzzle3D.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/SnakePuzzle3D";
			}};
			name = Release;
		}};
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
		GG000000 /* Build configuration list for PBXProject "SnakePuzzle3D" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				LL000001 /* Debug */,
				LL000002 /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
		GG000001 /* Build configuration list for PBXNativeTarget "SnakePuzzle3D" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				LL000003 /* Debug App */,
				LL000004 /* Release App */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
		GG000002 /* Build configuration list for PBXNativeTarget "SnakePuzzle3DTests" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				LL000005 /* Debug Tests */,
				LL000006 /* Release Tests */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
/* End XCConfigurationList section */

	}};
	rootObject = DD000001 /* Project object */;
}}
"""

    pbxproj_path = os.path.join(xcodeproj_dir, "project.pbxproj")
    with open(pbxproj_path, "w", encoding="utf-8") as f:
        f.write(pbxproj)
    print(f"Generated {pbxproj_path} ({len(pbxproj)} bytes)")

    # xcscheme
    xcscheme = """<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1530"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "FF000001"
               BuildableName = "SnakePuzzle3D.app"
               BlueprintName = "SnakePuzzle3D"
               ReferencedContainer = "container:SnakePuzzle3D.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES"
      shouldAutocreateTestPlan = "YES">
      <Testables>
         <TestableReference
            skipped = "NO">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "FF000002"
               BuildableName = "SnakePuzzle3DTests.xctest"
               BlueprintName = "SnakePuzzle3DTests"
               ReferencedContainer = "container:SnakePuzzle3D.xcodeproj">
            </BuildableReference>
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "FF000001"
            BuildableName = "SnakePuzzle3D.app"
            BlueprintName = "SnakePuzzle3D"
            ReferencedContainer = "container:SnakePuzzle3D.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "FF000001"
            BuildableName = "SnakePuzzle3D.app"
            BlueprintName = "SnakePuzzle3D"
            ReferencedContainer = "container:SnakePuzzle3D.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""
    xcscheme_path = os.path.join(xcshareddata_dir, "SnakePuzzle3D.xcscheme")
    with open(xcscheme_path, "w", encoding="utf-8") as f:
        f.write(xcscheme)
    print(f"Generated {xcscheme_path}")

    # contents.xcworkspacedata
    xcworkspacedata = """<?xml version="1.0" encoding="UTF-8"?>
<Workspace
   version = "1.0">
   <FileRef
      location = "self:">
   </FileRef>
</Workspace>
"""
    xcworkspacedata_path = os.path.join(xcworkspace_dir, "contents.xcworkspacedata")
    with open(xcworkspacedata_path, "w", encoding="utf-8") as f:
        f.write(xcworkspacedata)
    print(f"Generated {xcworkspacedata_path}")

if __name__ == "__main__":
    main()
