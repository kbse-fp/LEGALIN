# Image assets

Every image in `web/public/images/` is listed here with its source and licence. Add a row before adding an image; an image without a row here must not be committed.

Images are self-hosted (no hotlinking), so the demo works offline. Photos are WebP, at most 2000 px wide; illustrations are WebP with transparency, at most 480 px.

## Photos

| File                      | Used for                               | Source                                                                                                                                        | Author                | Licence                                          | Changes                                           |
| ------------------------- | -------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- | --------------------- | ------------------------------------------------ | ------------------------------------------------- |
| `images/latar-gelap.webp` | Home opening (behind the headline)     | [Unsplash: warm, golden light against a dark background](https://unsplash.com/photos/warm-golden-light-against-a-dark-background-XdOzuqqOrgs) | Tomáš Lištiak         | [Unsplash License](https://unsplash.com/license) | Resized to 2000 px, WebP                          |
| `images/latar-emas.webp`  | Home "Langkah" band (behind the cards) | [Unsplash: golden bokeh lights](https://unsplash.com/photos/golden-bokeh-lights-yZFtI-13QEE)                                                  | see the Unsplash page | [Unsplash License](https://unsplash.com/license) | Centre-cropped to 16:10, resized to 2000 px, WebP |

The Unsplash License allows free use, including commercial use, without permission or attribution; credit is given here anyway. It does not allow selling the photos unaltered or compiling them into a competing service.

## Illustrations

Line art from the Pearson Scott Foresman archive, donated to the Wikimedia Foundation and released into the public domain by the copyright holder. Licence checked on 2026-12-07 through the Wikimedia Commons API (`LicenseShortName: Public domain`).

| File                              | Shows                      | Used for                 | Source                                                                                                                        |
| --------------------------------- | -------------------------- | ------------------------ | ----------------------------------------------------------------------------------------------------------------------------- |
| `images/ilustrasi/pena-bulu.webp` | A man writing with a quill | Step "Isi profil usaha"  | [File:Quill (PSF).png](<https://commons.wikimedia.org/wiki/File:Quill_(PSF).png>)                                             |
| `images/ilustrasi/timbangan.webp` | Scales of justice          | Step "Periksa kewajiban" | [File:Balance - Scales of Justice (PSF).png](<https://commons.wikimedia.org/wiki/File:Balance_-_Scales_of_Justice_(PSF).png>) |
| `images/ilustrasi/gulungan.webp`  | An open scroll             | Step "Telusuri dasarnya" | [File:Scroll 2 (PSF).png](<https://commons.wikimedia.org/wiki/File:Scroll_2_(PSF).png>)                                       |

Changes: the white paper was made transparent (dark lines kept as the alpha channel), cropped to the drawing, and resized. On the page they are used as a CSS mask and filled with the caramel colour, so the files themselves stay black.
