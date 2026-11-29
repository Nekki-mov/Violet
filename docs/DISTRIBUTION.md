# Distribution checklist — review before public visibility

- [ ] Review all tracked files and local audit results for personal information, credentials, hostnames and unintended material.
- [ ] Verify licenses and copyright notices file by file for KDE-derived QML, C++, shaders, themes, and Kitty-derived Python. Retain the applicable license texts and satisfy the terms for each derivative. Preserve upstream notices.
- [ ] Verify provenance and permission for all SVGs, PNGs and other assets. Do not assume an installed image is redistributable.
- [ ] Determine the license for original Violet contributions, without relicensing third-party work. Add the appropriate license texts and attribution; do not label the whole project MIT/GPL without reviewing mixed terms.
- [ ] Do not publish compiled native binaries until the corresponding source and applicable distribution obligations are satisfied. Validate the build procedure and the resulting packages first.
- [ ] Keep anime images, original voice clips, fonts, cursors, private backups, hardware profiles and personal configuration outside the public repository unless explicitly cleared. The Kanon background in the tested candidate is a generated solid color, but other assets still need review.
- [ ] Review screenshots for usernames, notifications, IPs, personal messages, and artwork rights before adding them.
- [ ] Validate the portable package graphically on a clean compatible desktop. Document known bugs and recovery limitations.

Use a private GitHub repository while reviewing. This checklist is not legal clearance or an exhaustive secret scan. Public visibility and publishing a release are separate decisions.
