"""Add a simulator UI test target to a sibling copy of Godot's export."""
import json, subprocess, pathlib
out=pathlib.Path('build/ios/Checks.xcodeproj')
out.mkdir(exist_ok=True)
p=json.loads(subprocess.check_output(['plutil','-convert','json','-o','-','build/ios/SecretStation.xcodeproj/project.pbxproj']))
o=p['objects']
root=o[p['rootObject']]
def add(isa,**kw):
    k=f'ACDC{len(o):020X}'
    o[k]=dict(isa=isa,**kw)
    return k
src=add('PBXFileReference',path='../../ios/Controls.swift',sourceTree='SOURCE_ROOT',lastKnownFileType='sourcecode.swift')
prod=add('PBXFileReference',path='Controls.xctest',sourceTree='BUILT_PRODUCTS_DIR',explicitFileType='wrapper.cfbundle')
o[root['mainGroup']]['children'] += [src,prod]
phase=add('PBXSourcesBuildPhase',files=[add('PBXBuildFile',fileRef=src)],buildActionMask=2147483647,runOnlyForDeploymentPostprocessing=0)
settings=dict(PRODUCT_NAME='Controls',PRODUCT_BUNDLE_IDENTIFIER='com.smashew.milo.controls',GENERATE_INFOPLIST_FILE='YES',SWIFT_VERSION='5.0',TEST_TARGET_NAME='SecretStation',IPHONEOS_DEPLOYMENT_TARGET='16.0',TARGETED_DEVICE_FAMILY='1,2',SDKROOT='iphoneos')
cfg=add('XCConfigurationList',buildConfigurations=[add('XCBuildConfiguration',name=n,buildSettings=settings) for n in ('Debug','Release')],defaultConfigurationName='Debug')
dep=add('PBXTargetDependency',target=root['targets'][0])
root['targets'].append(add('PBXNativeTarget',name='Controls',productName='Controls',productReference=prod,productType='com.apple.product-type.bundle.ui-testing',buildConfigurationList=cfg,buildPhases=[phase],dependencies=[dep],buildRules=[]))
(out/'project.pbxproj').write_text(json.dumps(p))
