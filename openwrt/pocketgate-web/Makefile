include $(TOPDIR)/rules.mk

PKG_NAME:=pocketgate-web
PKG_VERSION:=1.0.0
PKG_RELEASE:=1
PKG_LICENSE:=MIT
PKG_MAINTAINER:=coolcoolteddy

include $(INCLUDE_DIR)/package.mk

define Package/pocketgate-web
  SECTION:=net
  CATEGORY:=Network
  TITLE:=PocketGate web console
  URL:=https://github.com/coolcoolteddy/PocketGate
  PKGARCH:=all
endef

define Package/pocketgate-web/description
 Static single-page console for the PocketGate router.
 Open http://<router-ip>/pocketgate/ after install.
endef

define Build/Prepare
	$(INSTALL_DIR) $(PKG_BUILD_DIR)
	$(CP) $(CURDIR)/../../web/index.html $(PKG_BUILD_DIR)/index.html
endef

define Build/Compile
endef

define Package/pocketgate-web/install
	$(INSTALL_DIR) $(1)/www/pocketgate
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/index.html $(1)/www/pocketgate/index.html
endef

define Package/pocketgate-web/postinst
#!/bin/sh
[ -x /etc/init.d/uhttpd ] && /etc/init.d/uhttpd restart >/dev/null 2>&1
exit 0
endef

$(eval $(call BuildPackage,pocketgate-web))
