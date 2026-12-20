class Kacmander < Formula
  desc "Text-mode dual-panel file manager (fork of GNU Midnight Commander)"
  homepage "https://github.com/matusfm/kacmander"
  url "https://github.com/matusfm/kacmander/archive/refs/tags/v4.8.33-1.tar.gz"
  sha256 "93ee058156fa263af073ac2f3cabd37cf0f401c49d1a8f83ca5e3ccbca10b4f0"
  license "GPL-3.0-or-later"

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "gettext"
  depends_on "glib"
  depends_on "libssh2"
  depends_on "ncurses"

  def install
    system "./autogen.sh"
    # keep config, data and helpers out of the paths that the midnight-commander formula uses
    system "./configure", "--prefix=#{prefix}",
                          "--sysconfdir=#{etc}/kacmander",
                          "--datadir=#{share}/kacmander-data",
                          "--libexecdir=#{libexec}/kacmander",
                          "--program-transform-name=s/^mc/kacmander/",
                          "--with-screen=ncurses",
                          "--disable-nls"
    # po/ is not configured here; skip it, same as the Debian package
    inreplace "Makefile", /^SUBDIRS = po /, "SUBDIRS = "
    system "make", "install"

    # helper names are symlinks to "mc", which this build does not install; point them at kacmander
    %w[edit view diff].each do |n|
      (bin/"kacmander#{n}").unlink if (bin/"kacmander#{n}").exist? || (bin/"kacmander#{n}").symlink?
      (bin/"kacmander#{n}").make_symlink("kacmander")
      (bin/"mc#{n}").unlink if (bin/"mc#{n}").symlink? || (bin/"mc#{n}").exist?
    end
  end

  test do
    assert_match "kacmander", shell_output("#{bin}/kacmander -V")
  end
end
