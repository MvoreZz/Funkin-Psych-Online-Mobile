# Fixes two problems in the hxluau library before an Android build.
# Method taken from TufoZinco/Psych-Online-Mobile.
import glob
import os
import re

ROOT = '.haxelib/hxluau/git'


def read(path):
    with open(path, encoding='utf-8') as f:
        return f.read()


def write(path, text):
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)


# 1. add_callback stores a numeric id, but the callback handler looks functions up by name.
lua_hx = ROOT + '/source/luau/Lua.hx'
text = read(lua_hx)
old = '        Lua.pushinteger(L, id);\n        Lua.pushcclosure(L, cpp.Callable.fromStaticFunction(callback_handler), fname, 1);'
new = '        Lua.pushstring(L, fname);\n        Lua.pushcclosure(L, cpp.Callable.fromStaticFunction(callback_handler), fname, 1);'
if old in text:
    write(lua_hx, text.replace(old, new))
    print('patched', lua_hx)
else:
    assert new in text, 'add_callback code not found in ' + lua_hx

# 2. The prebuilt Android libraries are Git LFS pointers, so compile Luau from source.
build_xml = ROOT + '/project/Build.xml'
text = read(build_xml)
if 'tag="luau17"' not in text:
    files = sorted(glob.glob(ROOT + '/project/luau/include/*.cpp'))
    files = [f for f in files if not f.endswith('/linit.cpp')]
    assert len(files) >= 30, files
    vendor = sorted(glob.glob(ROOT + '/vendor/luau/Ast/src/*.cpp')
                    + glob.glob(ROOT + '/vendor/luau/Compiler/src/*.cpp'))
    assert any(f.endswith('/Compiler/src/lcode.cpp') for f in vendor), vendor
    assert os.path.exists(ROOT + '/vendor/luau/Common/include/Luau/Common.h')

    tags = '<compilerflag value="-O3" /><compilerflag value="-DNDEBUG" />'
    tags += ''.join('<compilerflag value="-I${haxelib:hxluau}/vendor/luau/%s/include" />' % d
                    for d in ('Common', 'Ast', 'Compiler', 'CodeGen', 'VM'))
    tags += ''.join('<file name="${haxelib:hxluau}/project/luau/include/%s" />' % os.path.basename(f) for f in files)
    tags += ''.join('<file name="${haxelib:hxluau}/vendor/luau/%s" cxx_standard="17" tag="luau17" />' % f.split('/vendor/luau/')[1]
                    for f in vendor)

    anchor = '<file name="${haxelib:hxluau}/source/hxluau/LuauInit.cpp" />'
    assert anchor in text, 'LuauInit.cpp entry not found in ' + build_xml
    text = text.replace(anchor, anchor + tags, 1)
    text = re.sub(r'<section if="android">.*?</section>', '', text, flags=re.S)
    write(build_xml, text)
    print('patched', build_xml, len(files) + len(vendor), 'Luau sources')
  
