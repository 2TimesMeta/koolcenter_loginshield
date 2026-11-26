#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""koolcenter 软件中心插件打包脚本（规范实现）

按 koolshare/koolcenter 上游 softcenter/build_base.sh 的产物约定构建：

1. 读取 config.json.js（module / version / changelog ...）；
2. 把 version 写入 <module>/version（打包进插件的版本文件）；
3. 打包 <module>/ → <module>.tar.gz，**顶层目录必须是 <module>/**；
4. 计算 tar.gz 的 md5，回写 config.json.js 的 md5 字段；
5. 生成仓库根 version 文件：第 1 行版本号、第 2 行 md5（软件中心索引读取）；
6. 回写 config.json.js 的 changelog（取 Changelog.txt 最新一条）与 build_date。

用法: python3 build.py [--keep-md5]
"""

import argparse
import datetime
import hashlib
import json
import os
import re
import sys
import tarfile

ROOT = os.path.dirname(os.path.abspath(__file__))
CONF = os.path.join(ROOT, 'config.json.js')
CHANGELOG = os.path.join(ROOT, 'Changelog.txt')

# 打包时必须排除的构建产物 / 版本控制 / 编辑器垃圾
JUNK_NAMES = {'.git', '.gitignore', '__pycache__', '.DS_Store'}
JUNK_SUFFIX = ('.pyc', '~', '.swp')


def md5sum(path):
    h = hashlib.md5()
    with open(path, 'rb') as fh:
        for chunk in iter(lambda: fh.read(65536), b''):
            h.update(chunk)
    return h.hexdigest()


def load_conf():
    with open(CONF, 'r', encoding='utf-8') as fh:
        return json.load(fh)


def save_conf(conf):
    with open(CONF, 'w', encoding='utf-8') as fh:
        json.dump(conf, fh, sort_keys=True, indent=4, ensure_ascii=False)
        fh.write('\n')


def latest_changelog():
    """从 Changelog.txt 取最新一条：第一条版本号行之后的正文，直到下一条版本号行。

    文件开头可能先有标题块（如 "KoolCenter LoginShield Changelog" 与 ==== 分隔线），
    这些内容不属于任何版本，必须跳过，否则会被当成最新更新摘要。
    """
    if not os.path.isfile(CHANGELOG):
        return ''
    lines = []
    started = False
    with open(CHANGELOG, 'r', encoding='utf-8', errors='replace') as fh:
        for raw in fh:
            line = raw.strip()
            if re.match(r'^[0-9]+\.[0-9]', line):
                if started:
                    break          # 下一条版本号，结束
                started = True     # 第一条版本号，开始收集
                continue
            if not started:
                continue           # 标题块 / 分隔线
            if line:
                lines.append(line)
    return ' '.join(lines)[:500]


def write_root_version(version, digest):
    """仓库根 version：第 1 行版本号、第 2 行 md5（与上游 build_base.sh 一致）。"""
    with open(os.path.join(ROOT, 'version'), 'w', encoding='utf-8') as fh:
        fh.write('%s\n%s\n' % (version, digest))


def _filter(info):
    base = os.path.basename(info.name)
    if base in JUNK_NAMES or base.endswith(JUNK_SUFFIX):
        return None
    return info


def build(keep_md5=False):
    conf = load_conf()
    module = conf.get('module', '')
    version = conf.get('version', '0.0.0')
    if not module:
        sys.exit('config.json.js: missing "module"')
    module_dir = os.path.join(ROOT, module)
    if not os.path.isdir(module_dir):
        sys.exit('module directory not found: %s' % module_dir)
    if not os.path.isfile(os.path.join(module_dir, 'install.sh')):
        sys.exit('missing %s/install.sh' % module)
    if not os.path.isfile(os.path.join(module_dir, 'uninstall.sh')):
        sys.exit('missing %s/uninstall.sh' % module)
    if not os.path.isfile(os.path.join(module_dir, 'webs',
                                       'Module_%s.asp' % module)):
        sys.exit('missing %s/webs/Module_%s.asp' % (module, module))
    if not os.path.isfile(os.path.join(module_dir, '.valid')):
        sys.exit('missing %s/.valid' % module)

    # 版本文件：打包进插件，安装脚本从它读取版本号
    with open(os.path.join(module_dir, 'version'), 'w', encoding='utf-8') as fh:
        fh.write(version + '\n')

    tar_path = os.path.join(ROOT, module + '.tar.gz')
    if os.path.exists(tar_path):
        os.unlink(tar_path)

    with tarfile.open(tar_path, 'w:gz') as tar:
        tar.add(module_dir, arcname=module, filter=_filter)

    digest = md5sum(tar_path)

    if not keep_md5:
        conf['md5'] = digest
        if 'changelog' not in conf or not conf.get('changelog'):
            conf['changelog'] = latest_changelog()
        conf['build_date'] = datetime.datetime.now().strftime('%Y-%m-%d_%H:%M:%S')
        save_conf(conf)
        write_root_version(version, digest)
    else:
        write_root_version(version, conf.get('md5', digest))

    size = os.path.getsize(tar_path)
    print('built %s' % tar_path)
    print('  module    : %s' % module)
    print('  version   : %s' % version)
    print('  size      : %d bytes' % size)
    print('  md5       : %s' % digest)
    print('  root ver  : version=%s md5=%s' % (version, conf.get('md5', digest)))
    return tar_path


def main():
    ap = argparse.ArgumentParser(description='Build the koolcenter plugin package')
    ap.add_argument('--keep-md5', action='store_true',
                    help='do not rewrite md5 / changelog / build_date in config.json.js')
    args = ap.parse_args()
    build(keep_md5=args.keep_md5)


if __name__ == '__main__':
    main()
