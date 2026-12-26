import gdscript from './highlight/gdscript.js'

const app = {
    languageDropdownCreated: false,
    readerVersionKey: 'stride-docs-version',
    iconLinks: [
        {
            icon: 'github',
            href: 'https://github.com/stride3d/stride',
            title: 'GitHub'
        },
        {
            icon: 'discord',
            href: 'https://discord.gg/f6aerfE',
            title: 'Discord'
        },
        {
            icon: 'twitter',
            href: 'https://twitter.com/stridedotnet',
            title: 'Twitter'
        }
    ],
    waitForNavbarAndAddLanguageNavigation: function () {
        // Select the target node to observe for changes
        const targetNode = document.getElementById("navbar");

        // If the target node is not found, display an error and exit
        if (!targetNode) {
            console.log('Navbar element not found');
            return;
        }

        // Callback function to execute when the desired element is injected
        const callback = async (mutationsList, observer) => {
            for (const mutation of mutationsList) {
                if (mutation.type === 'childList') {
                    const navElement = document.querySelector('.navbar-nav');
                    if (navElement) {

                        // Call your function to add the language navigation
                        try {
                            await this.addLanguageNavigation();
                            console.log('Language navigation added successfully');
                        } catch (err) {
                            console.log('Failed to add language navigation:', err);
                        }

                        // Disconnect the observer once the element is found
                        observer.disconnect();

                        return;
                    }
                }
            }
        };

        // Create an observer instance with the callback function
        const observer = new MutationObserver(callback);

        // Options for the observer (which mutations to observe)
        const config = { childList: true, subtree: true };

        // Start observing the target node for configured mutations
        observer.observe(targetNode, config);
    },
    createLanguageLink: function (language, pattern) {

        const languageLink = document.createElement('a');
        languageLink.classList.add('dropdown-item');
        languageLink.href = window.location.href.replace(pattern, `/${language.Code}/`);
        languageLink.textContent = language.Name;
        return languageLink;

    },
    createLanguageItem: function (language, pattern) {

        const languageItem = document.createElement('li');
        languageItem.appendChild(this.createLanguageLink(language, pattern));

        return languageItem;
    },
    createLanguageDropdown: function (languages, pattern) {

        const languageDropdown = document.createElement('li');
        languageDropdown.classList.add('nav-item', 'dropdown');

        const languageDropdownLink = document.createElement('a');
        languageDropdownLink.classList.add('nav-link', 'dropdown-toggle');
        languageDropdownLink.href = '#';
        languageDropdownLink.role = 'button';
        languageDropdownLink.setAttribute('data-bs-toggle', 'dropdown');
        languageDropdownLink.setAttribute('aria-expanded', 'false');
        languageDropdownLink.textContent = '🌐';

        const dropdownMenu = document.createElement('ul');
        dropdownMenu.classList.add('dropdown-menu');

        languages.forEach(language => {
            const languageItem = this.createLanguageItem(language, pattern);
            dropdownMenu.appendChild(languageItem);
        });

        languageDropdown.appendChild(languageDropdownLink);
        languageDropdown.appendChild(dropdownMenu);

        return languageDropdown;
    },
    addLanguageNavigation: async function () {

        if (this.languageDropdownCreated) return;

        const navElement = document.querySelector('.navbar-nav');

        if (!navElement) {
            console.log('Navbar not found');
            return;
        }

        // Build the dynamic URL for languages.json
        const currentURL = new URL(window.location.href);
        const urlSegments = currentURL.pathname.split('/');
        const baseURL = `${currentURL.origin}/${urlSegments[1]}/${urlSegments[2]}/languages.json`;

        // Fetching the JSON from the URL
        let languages;

        try {
            const response = await fetch(baseURL);

            if (!response.ok) {
                console.error('Failed to fetch languages.json');

                return;
            }

            languages = await response.json();

        } catch (error) {

            console.error(`Error fetching languages: ${error}`);

            return;
        }

        const enabledLanguages = languages.filter(language => language.Enabled);

        if (enabledLanguages.length === 1) return;

        const languageCodes = enabledLanguages.map(language => language.Code).join('|');
        const pattern = new RegExp(`\\/(?:${languageCodes})\\/`, 'i');

        const languageDropdown = this.createLanguageDropdown(enabledLanguages, pattern);
        navElement.appendChild(languageDropdown);
        this.languageDropdownCreated = true;
    },
    addVersionNavigation: function () {

        const version = document.getElementById("toc");
        const selectHtml = `
        <select id="stride-current-version" class="form-select mb-2 form-select-sm" aria-label="Default select for verion">
            <option selected>Latest</option>
        </select>`;

        version.insertAdjacentHTML("afterbegin", selectHtml);
    },
    loadVersions: function () {

        fetch('/versions.json')
            .then(response => {
                if (!response.ok) {
                    throw new Error('Error loading versions.json: ' + response.statusText);
                }
                return response.json();
            })
            .then(data => {
                const selectElement = document.getElementById("stride-current-version");
                selectElement.innerHTML = '';

                data.docs.forEach(doc => {
                    const option = document.createElement('option');
                    option.value = doc.url;
                    option.textContent = doc.url === data.latest ? `${doc.name} (latest)` : doc.name;
                    selectElement.appendChild(option);
                });

                const urlSplits = window.location.pathname.split('/');
                let urlVersion = urlSplits[1];
                if (urlVersion === 'latest') {
                    urlVersion = data.latest;
                }

                selectElement.value = urlVersion;
                selectElement.dispatchEvent(new Event('change'));
                this.redirectToCurrentDocVersion(data.latest);

                if (urlVersion != 'latest' && urlVersion != data.latest) {
                    let isBeta = data.betas.includes(urlVersion);
                    this.createSwitchToLatestNotification(isBeta, data.latest);
                }

            }).catch(error => {
                console.log('Error loading or processing versions.json:', error);
            });
    },
    changeUrlVersion: async function (targetVersion, latestCode) {
        const hostVersion = window.location.host;
        const pathVersion = window.location.pathname;

        const versionCode = targetVersion === latestCode ? "latest" : targetVersion;

        // Generate page URL in other version
        let newAddress = '//' + hostVersion + '/' + versionCode + '/' + pathVersion.substring(pathVersion.indexOf('/', 1) + 1);

        // Check if address exists
        await fetch(newAddress, { method: 'HEAD' })
            .then(response => {
                if (!response.ok) {
                    // It didn't work, let's just go to the top page of the section (i.e. manual, api, release notes, etc.)
                    newAddress = '//' + hostVersion + '/' + versionCode + '/' + pathVersion.split('/')[2];
                    if (pathVersion.split('/').length >= 4) {
                        newAddress += '/' + pathVersion.split('/')[3];
                    }
                }
            })
            .catch(error => {
                console.log('Error checking URL:', error);
            });

        return newAddress;
    },
    redirectToCurrentDocVersion: function (latestCode) {

        const selectElement = document.getElementById('stride-current-version');

        selectElement.addEventListener('change', async () => {
            window.location.href = await this.changeUrlVersion(selectElement.value, latestCode);
        });
    },
    // Unversioned pages (/en/..., see versions.json) are shared by all versions: their links to the versioned documentation
    // (/latest/... in the navbar, /en/manual/... in search results) go to the version the reader comes from, given as ?v=
    // by the redirects of the site (BuildSiteRoot.ps1) and remembered while browsing these pages. Without it, they go to latest.
    keepReaderVersion: async function () {
        const url = new URL(window.location.href);
        const requestedVersion = url.searchParams.get('v');
        if (requestedVersion !== null) {
            // The address of an unversioned page has no version, i.e. when shared
            url.searchParams.delete('v');
            history.replaceState(history.state, '', url);
        }
        let version = requestedVersion;
        try {
            version ??= sessionStorage.getItem(this.readerVersionKey);
        } catch {
            // Storage can be unavailable (i.e. some private modes)
        }
        if (!version) return;

        let versions;
        try {
            versions = await (await fetch('/versions.json')).json();
        } catch (error) {
            console.log('Error loading versions.json:', error);
            return;
        }
        // Only a hosted version: latest, or an old link to a version that isn't (i.e. /2.0/ReleaseNotes/), go to latest
        const isHosted = (versions.docs || []).some(doc => doc.url === version);
        if (requestedVersion !== null) {
            try {
                if (isHosted) {
                    sessionStorage.setItem(this.readerVersionKey, version);
                } else {
                    sessionStorage.removeItem(this.readerVersionKey);
                }
            } catch {
                // Storage can be unavailable (i.e. some private modes)
            }
        }
        if (!isHosted) return;
        const unversioned = versions.unversioned || [];

        const versionedHref = href => {
            const url = new URL(href, window.location.href);
            const match = url.origin === window.location.origin && url.pathname.match(/^\/(latest\/)?([a-z]{2})\/(.*)$/);
            if (!match) return null;
            const section = match[3].split('/')[0];
            if (!match[1] && (!section || unversioned.includes(section))) return null;
            return `/${version}/${match[2]}/${match[3]}${url.search}${url.hash}`;
        };
        const updateLink = event => {
            const link = event.target.closest && event.target.closest('a[href]');
            const href = link && versionedHref(link.href);
            if (href) link.href = href;
        };
        document.addEventListener('click', updateLink, true);
        document.addEventListener('auxclick', updateLink, true);
    },
    /**
     * A page of the upgrade guide (/en/upgrade/X.Y.html): the reader picks the version they upgrade from, which hides the sections
     * that this version already has. An upgrade step's version is in its ID; another section's versions are in its first
     * paragraph, "Since Stride 4.5.3, changed in 4.5.11" (see conceptual.extension.js). A section without a version always shows.
     */
    addUpgradeVersions: function () {
        const marker = /\/upgrade\//.test(window.location.pathname) && document.querySelector('article .step-id, article > .since-version');
        const article = marker && marker.closest('article');
        if (!article) return;

        const compare = (a, b) => {
            const x = a.split('.').map(Number), y = b.split('.').map(Number);
            for (let i = 0; i < Math.max(x.length, y.length); i++) {
                if ((x[i] || 0) !== (y[i] || 0)) return (x[i] || 0) - (y[i] || 0);
            }
            return 0;
        };
        const level = element => /^H[1-6]$/.test(element.tagName) ? Number(element.tagName[1]) : 0;

        // A section is a ### or #### heading and what follows it up to a heading of its level or above. A ### with #### under it
        // is an area: it shows while one of its sections does.
        const sections = [...article.querySelectorAll(':scope > h3, :scope > h4')].map(heading => {
            const content = [];
            for (let e = heading.nextElementSibling; e && !(level(e) && level(e) <= level(heading)); e = e.nextElementSibling) {
                content.push(e);
            }
            const section = { heading, content, versions: [], isArea: content.some(e => e.tagName === 'H4') };
            const stepId = heading.querySelector('.step-id');
            if (stepId) {
                const match = stepId.textContent.match(/-(\d+\.\d+\.\d+)-/);
                if (match) section.versions = [match[1]];
            } else if (content.length && content[0].classList.contains('since-version')) {
                section.versions = content[0].textContent.match(/\d+\.\d+\.\d+/g);
            }
            return section;
        });
        const versions = [...new Set(sections.flatMap(section => section.versions))].sort(compare);
        if (!versions.length) return;

        const storageKey = `stride-docs-upgrade-from-${window.location.pathname}`;
        const picker = document.createElement('p');
        picker.className = 'upgrade-from';
        const select = document.createElement('select');
        select.className = 'form-select form-select-sm';
        select.add(new Option(`a version older than ${versions[0]}`, ''));
        for (const version of versions) select.add(new Option(`Stride ${version}`, version));
        const status = document.createElement('span');
        picker.append('I upgrade from ', select, status);
        (article.querySelector(':scope > h2') || marker).before(picker);

        const apply = () => {
            const from = select.value;
            const hidden = new Set(sections.filter(section =>
                from && section.versions.length && section.versions.every(version => compare(version, from) <= 0)));
            for (const area of sections.filter(section => section.isArea)) {
                const inArea = sections.filter(section => !section.isArea && area.content.includes(section.heading));
                if (inArea.length && inArea.every(section => hidden.has(section))) hidden.add(area);
            }
            for (const section of sections) {
                for (const element of [section.heading, ...section.content]) element.hidden = false;
            }
            for (const section of hidden) {
                for (const element of [section.heading, ...section.content]) element.hidden = true;
            }
            const count = [...hidden].filter(section => !section.isArea).length;
            status.textContent = count ? ` (${count} section${count > 1 ? 's' : ''} that Stride ${from} already has hidden)` : '';
            try {
                if (from) localStorage.setItem(storageKey, from); else localStorage.removeItem(storageKey);
            } catch { }
        };
        // A link to a section that the choice hides shows the whole page again
        const showTarget = () => {
            const target = window.location.hash && document.getElementById(decodeURIComponent(window.location.hash.slice(1)));
            if (target && target.hidden) {
                select.value = '';
                apply();
                target.scrollIntoView();
            }
        };

        try {
            const stored = localStorage.getItem(storageKey);
            if (stored && versions.includes(stored)) select.value = stored;
        } catch { }
        select.addEventListener('change', apply);
        window.addEventListener('hashchange', showTarget);
        apply();
        showTarget();
    },
    // An image opens at full size in PhotoSwipe, with the page's other images before and after it, instead of
    // in the new tab of the link to its file that docfx wraps it in. An image without that link opens only
    // when the page shows it smaller than its file. An image in a link to anything else keeps its link, and a
    // hidden one (the image of the other theme, or of a section the reader hid) is out of the gallery.
    addImageViewer: function () {
        const article = document.querySelector('article');
        if (!article) {
            return;
        }

        const withoutFragment = url => url.split('#')[0];
        const isZoomable = img => {
            if (img.clientWidth === 0 || img.naturalWidth === 0) {
                return false;
            }
            const link = img.closest('a');
            if (link) {
                return withoutFragment(link.href) === withoutFragment(img.src);
            }
            return img.naturalWidth > img.clientWidth + 1;
        };
        const update = img => {
            const zoomable = isZoomable(img);
            img.classList.toggle('zoomable', zoomable);
            // Without a link, the image itself takes the focus
            if (zoomable && !img.closest('a')) {
                img.tabIndex = 0;
            } else {
                img.removeAttribute('tabindex');
            }
        };

        // The size of an image changes when it loads, when the window or the theme changes, and when its section shows
        const resizeObserver = new ResizeObserver(entries => entries.forEach(entry => update(entry.target)));
        article.querySelectorAll('img').forEach(img => {
            resizeObserver.observe(img);
            img.addEventListener('load', () => update(img));
        });
        // and docfx wraps it in a link to its file after the page starts
        new MutationObserver(() => article.querySelectorAll('img').forEach(update)).observe(article, { childList: true, subtree: true });

        let lightbox;
        const open = async img => {
            const images = [...article.querySelectorAll('img')].filter(isZoomable);
            const index = images.indexOf(img);
            if (index < 0) {
                return;
            }

            if (!lightbox) {
                const stylesheet = document.createElement('link');
                stylesheet.rel = 'stylesheet';
                stylesheet.href = new URL('./photoswipe/photoswipe.css', import.meta.url).href;
                document.head.appendChild(stylesheet);

                const { default: PhotoSwipeLightbox } = await import('./photoswipe/photoswipe-lightbox.esm.min.js');
                lightbox = new PhotoSwipeLightbox({
                    pswpModule: () => import('./photoswipe/photoswipe.esm.min.js'),
                    bgOpacity: 0.9,
                    // Room under the image for its caption, except on a phone
                    paddingFn: viewport => ({ top: 0, bottom: viewport.x < 600 ? 0 : 64, left: 0, right: 0 })
                });
                // The image's alt text is its caption
                lightbox.on('uiRegister', () => {
                    lightbox.pswp.ui.registerElement({
                        name: 'caption',
                        order: 9,
                        isButton: false,
                        appendTo: 'root',
                        onInit: (element, pswp) => {
                            pswp.on('change', () => {
                                element.textContent = pswp.currSlide.data.alt || '';
                            });
                        }
                    });
                });
                lightbox.init();
            }

            lightbox.loadAndOpen(index, images.map(image => ({
                src: image.currentSrc || image.src,
                msrc: image.currentSrc || image.src,
                width: image.naturalWidth,
                height: image.naturalHeight,
                alt: image.alt,
                element: image
            })));
        };

        // A click on the image, or Enter on its link
        article.addEventListener('click', e => {
            const img = e.target.closest('img') || e.target.closest('a')?.querySelector(':scope > img');
            if (img && isZoomable(img)) {
                e.preventDefault();
                open(img);
            }
        });
        article.addEventListener('keydown', e => {
            const img = e.target.closest('img');
            if (img && isZoomable(img) && (e.key === 'Enter' || e.key === ' ')) {
                e.preventDefault();
                open(img);
            }
        });
    },
    createSwitchToLatestNotification: async function (isBeta, latestVersion) {
        const target = document.querySelector("div.actionbar");

        const alertType = isBeta ? "alert-secondary" : "alert-danger";
        const latestLink = await this.changeUrlVersion(latestVersion, latestVersion);
        const description = isBeta ?
            "You are viewing documentation for a <b>beta version</b> of Stride." :
            "You are viewing documentation for an <b>older version</b> of Stride.";

        const html = `
            <div class="switch-to-latest-notice g-0">
                <div class="alert ${alertType} alert-dismissible d-flex">
                    <div class="pe-2">
                        <i class="bi bi-exclamation-circle fs-5"></i>
                    </div>
                    <div>
                        <span>${description}</span>
                        <a href="${latestLink}">Switch to latest</a>
                    </div>
                    <button type="button" class="btn-close ps-2" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </div>
            `

        target.insertAdjacentHTML("beforebegin", html);
    },
    start: function () {

        this.addImageViewer();

        // i.e. /en/contributors/index.html, as opposed to /4.4/en/manual/index.html
        const isUnversioned = /^[a-z]{2}$/.test(window.location.pathname.split('/')[1]);
        if (isUnversioned) {
            // These pages have no version, and only exist in English
            this.keepReaderVersion();
            this.addUpgradeVersions();
            return;
        }

        this.waitForNavbarAndAddLanguageNavigation();

        // Pages without a table of contents have nowhere to put the version selector,
        // and throwing here would stop docfx from rendering the rest of the page (i.e. the navbar)
        if (document.getElementById("toc")) {
            this.addVersionNavigation();
            this.loadVersions();
        }
    },
    configureHljs: function (hljs) {
        hljs.registerLanguage('gdscript', gdscript);
    }
};

app.start = app.start.bind(app);

export default app;
