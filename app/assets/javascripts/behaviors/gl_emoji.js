import installCustomElements from 'document-register-element';
import isEmojiUnicodeSupported from '../emoji/support';
import { initEmojiMap, getEmojiInfo, emojiFallbackImageSrc } from '../emoji';

installCustomElements(window);

export default function installGlEmojiElement() {
  const GlEmojiElementProto = Object.create(HTMLElement.prototype);
  GlEmojiElementProto.createdCallback = function createdCallback() {
    let emojiUnicode = this.textContent.trim();
    const { name, fallbackSrc, fallbackSpriteClass } = this.dataset;
    let { unicodeVersion } = this.dataset;

    initEmojiMap()
      .then(map => {
        if (!unicodeVersion) {
          const emojiInfo = getEmojiInfo(name);

          if (emojiInfo) {
            console.log('EMOJI INFO : ', emojiInfo);
            unicodeVersion = emojiInfo.uni;
            emojiUnicode = emojiInfo.c;
            this.innerHTML = emojiInfo.c;

            this.title = emojiInfo.des;

            const fallbackImageSrc = emojiFallbackImageSrc(name);
          }
        }

        /* let contents = emojiInfo.c;
        if (opts.forceFallback && !opts.sprite) {
          contents = emojiImageTag(name, fallbackImageSrc);
        } */

        console.log('EMOJI TAG : ', this.dataset);

        const isEmojiUnicode =
          this.childNodes &&
          Array.prototype.every.call(this.childNodes, childNode => childNode.nodeType === 3);
        const hasImageFallback = fallbackSrc && fallbackSrc.length > 0;
        const hasCssSpriteFalback = fallbackSpriteClass && fallbackSpriteClass.length > 0;

        if (
          emojiUnicode &&
          isEmojiUnicode &&
          !isEmojiUnicodeSupported(emojiUnicode, unicodeVersion)
        ) {
          // CSS sprite fallback takes precedence over image fallback
          if (hasCssSpriteFalback) {
            if (!gon.emoji_sprites_css_added && gon.emoji_sprites_css_path) {
              const emojiSpriteLinkTag = document.createElement('link');
              emojiSpriteLinkTag.setAttribute('rel', 'stylesheet');
              emojiSpriteLinkTag.setAttribute('href', gon.emoji_sprites_css_path);
              document.head.appendChild(emojiSpriteLinkTag);
              gon.emoji_sprites_css_added = true;
            }
            // IE 11 doesn't like adding multiple at once :(
            this.classList.add('emoji-icon');
            this.classList.add(fallbackSpriteClass);
          } else {
            import(/* webpackChunkName: 'emoji' */ '../emoji')
              .then(({ emojiImageTag }) => {
                initEmojiMap(map)
                  .then(() => {
                    if (hasImageFallback) {
                      this.innerHTML = emojiImageTag(name, fallbackSrc);
                    } else {
                      const src = emojiFallbackImageSrc(name);
                      this.innerHTML = emojiImageTag(name, src);
                    }
                  })
                  .catch(() => {});
              })
              .catch(() => {
                // do nothing
              });
          }
        }
      })
      .catch(() => {});
  };

  document.registerElement('gl-emoji', {
    prototype: GlEmojiElementProto,
  });
}
