export function initializeLogoCoverRotation(logo, sources) {
  const frames = [
    logo.querySelector('.Q_LogoFrame--first'),
    logo.querySelector('.Q_LogoFrame--second')
  ]

  const urls = [
    ...new Set(
      sources.map(url => new URL(url, document.baseURI).href)
    )
  ]

  if (frames.some(frame => !frame) || urls.length < 2) {
    return () => {}
  }

  let current = frames.map(frame => frame.src)
  let prepared = null
  let loading = false
  let stopped = false

  function choosePair() {
    const unused = urls.filter(url => !current.includes(url))

    const pool = unused.length >= 2 ? unused : [...urls]

    const first = pool.splice(
      Math.floor(Math.random() * pool.length),
      1
    )[0]

    const second = pool[
      Math.floor(Math.random() * pool.length)
    ]

    return [first, second]
  }

  function applyPair(pair) {
    current = pair

    frames.forEach((frame, index) => {
      frame.src = pair[index]
    })
  }

  async function prepareNext() {
    if (loading || prepared || stopped) return

    loading = true

    const pair = choosePair()

    try {
      await Promise.all(
        pair.map(url => {
          const image = new Image()
          image.src = url
          return image.decode()
        })
      )

      if (!stopped) {
        prepared = pair
      }
    } catch {
      prepared = null
    } finally {
      loading = false
    }
  }

  function advance(event) {
    if (
      event.animationName !== 'gars-logo-frame' ||
      !event.target.matches('.Q_LogoFrame--symbol')
    ) {
      return
    }

    if (prepared) {
      applyPair(prepared)
      prepared = null
    }

    prepareNext()
  }

  applyPair(choosePair())

  logo.addEventListener('animationstart', advance)
  logo.addEventListener('animationiteration', advance)

  return () => {
    stopped = true

    logo.removeEventListener('animationstart', advance)
    logo.removeEventListener('animationiteration', advance)
  }
}