class Dconf < Formula
  desc "GSettings backend that lets Homebrew's GLib read GNOME desktop settings"
  homepage "https://wiki.gnome.org/Projects/dconf"
  url "https://download.gnome.org/sources/dconf/51/dconf-51.0.tar.xz"
  sha256 "e65c1b7867f836faad9f9ee04acf5c5a6cae2bbc784833fe093207e0cb590248"
  license "LGPL-2.1-or-later"

  bottle do
    root_url "https://github.com/aiyazmostofa/homebrew-tap/releases/download/dconf-51.0"
    sha256 cellar: :any, x86_64_linux: "2b3cac20bcec809564dcb01937e084e14551ef93a3f2a37326e0b9245dda5ca6"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "glib"
  depends_on :linux

  def install
    system "meson", "setup", "build", "--force-fallback-for=gvdb",
                                      "-Dbash_completion=false", "-Dman=false", "-Dvapi=false",
                                      *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
    rm lib/"gio/modules/giomodule.cache"
  end

  test do
    (testpath/"db.d/test").write <<~INI
      [dconf/test]
      enabled=true
    INI
    system bin/"dconf", "compile", testpath/"db", testpath/"db.d"

    (testpath/"profile").write "file-db:#{testpath}/db\n"

    (testpath/"dconf.test.gschema.xml").write <<~XML
      <schemalist>
        <schema id="dconf.test" path="/dconf/test/">
          <key name="enabled" type="b"><default>false</default></key>
        </schema>
      </schemalist>
    XML

    glib = formula_opt_bin("glib")
    system glib/"glib-compile-schemas", testpath

    output = shell_output("env -i DCONF_PROFILE=#{testpath}/profile GSETTINGS_SCHEMA_DIR=#{testpath} " \
                          "#{glib}/gsettings get dconf.test enabled")
    assert_equal "true\n", output
  end
end
