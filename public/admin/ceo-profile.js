(() => {
    'use strict';

    // Disable right-click, zoom, and inspect-element shortcuts in CEO portal
    document.addEventListener('contextmenu', (e) => e.preventDefault());
    document.addEventListener('wheel', (e) => {
        if (e.ctrlKey || e.metaKey) e.preventDefault();
    }, { passive: false });
    document.addEventListener('gesturestart', (e) => e.preventDefault());
    document.addEventListener('gesturechange', (e) => e.preventDefault());
    document.addEventListener('gestureend', (e) => e.preventDefault());
    document.addEventListener('keydown', (e) => {
        const key = (e.key || '').toLowerCase();
        const mod = e.ctrlKey || e.metaKey;
        if (
            e.key === 'F12' ||
            (mod && e.shiftKey && (key === 'i' || key === 'j' || key === 'c')) ||
            (mod && key === 'u') ||
            (mod && (key === '+' || key === '=' || key === '-' || key === '_' || key === '0'))
        ) {
            e.preventDefault();
        }
    });

    const userSpan = document.getElementById('ceo-user')
        || document.getElementById('nav-user')
        || document.getElementById('approval-user');
    function notifySwal(message, isError = false) {
        if (typeof window.Swal !== 'undefined') {
            window.Swal.fire({
                icon: isError ? 'error' : 'success',
                title: isError ? 'Error' : 'Success',
                text: String(message || ''),
                confirmButtonColor: '#0066cc'
            });
        }
    }
    const signOutBtn = document.getElementById('ceo-sign-out')
        || document.getElementById('nav-sign-out')
        || document.getElementById('approval-sign-out');
    const navSwitch = document.querySelector('.account-area .ceo-nav-layout-switch');
    const accountArea = userSpan ? userSpan.closest('.account-area') : null;
    if (!userSpan || !signOutBtn || !accountArea) return;

    function svgIcon(paths) {
        const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        svg.setAttribute('viewBox', '0 0 24 24');
        svg.setAttribute('fill', 'none');
        svg.setAttribute('stroke', 'currentColor');
        svg.setAttribute('stroke-width', '1.9');
        svg.setAttribute('stroke-linecap', 'round');
        svg.setAttribute('stroke-linejoin', 'round');
        svg.setAttribute('aria-hidden', 'true');
        for (const d of paths) {
            const p = document.createElementNS('http://www.w3.org/2000/svg', 'path');
            p.setAttribute('d', d);
            svg.appendChild(p);
        }
        return svg;
    }

    // Keep #ceo-user in DOM so existing inline scripts can update its textContent,
    // while displaying the "Hi, Name [Initial]" trigger from image 1.
    userSpan.classList.add('ceo-sr-only');
    const roleBadge = accountArea.querySelector('.badge');
    if (roleBadge) roleBadge.remove();

    const trigger = document.createElement('button');
    trigger.type = 'button';
    trigger.className = 'ceo-profile-trigger';
    trigger.setAttribute('aria-haspopup', 'dialog');
    trigger.setAttribute('aria-expanded', 'false');
    trigger.setAttribute('aria-label', 'Open account profile');

    const greeting = document.createElement('span');
    greeting.className = 'ceo-profile-greeting';
    greeting.append('Hi, ');
    const firstNameEl = document.createElement('strong');
    firstNameEl.textContent = roleBadge ? roleBadge.textContent.trim() : 'Account';
    greeting.append(firstNameEl);

    const avatarBtn = document.createElement('span');
    avatarBtn.className = 'ceo-profile-avatar-btn';
    avatarBtn.textContent = 'C';

    trigger.append(greeting, avatarBtn);
    accountArea.append(trigger);

    // Build Account Profile drawer (image 2)
    const backdrop = document.createElement('div');
    backdrop.className = 'ceo-profile-backdrop';
    backdrop.hidden = true;

    const drawer = document.createElement('aside');
    drawer.className = 'ceo-profile-drawer';
    drawer.setAttribute('role', 'dialog');
    drawer.setAttribute('aria-modal', 'true');
    drawer.setAttribute('aria-labelledby', 'ceo-profile-title');
    drawer.hidden = true;

    const header = document.createElement('div');
    header.className = 'ceo-profile-header';
    const title = document.createElement('h2');
    title.id = 'ceo-profile-title';
    title.textContent = 'Account Profile';
    const closeBtn = document.createElement('button');
    closeBtn.type = 'button';
    closeBtn.className = 'ceo-profile-close';
    closeBtn.setAttribute('aria-label', 'Close account profile');
    closeBtn.textContent = '×';
    header.append(title, closeBtn);

    const body = document.createElement('div');
    body.className = 'ceo-profile-body';

    const card = document.createElement('div');
    card.className = 'ceo-profile-card';
    const photoWrap = document.createElement('div');
    photoWrap.className = 'ceo-profile-photo-wrap';
    const photoBox = document.createElement('div');
    photoBox.className = 'ceo-profile-photo';
    photoBox.textContent = 'C';
    let activePreviewImg = null;
    let activePreviewUploadBtn = null;

    photoBox.addEventListener('click', () => {
        const img = photoBox.querySelector('img');
        if (!img || !img.src) return;
        const modal = document.createElement('dialog');
        modal.className = 'ceo-photo-preview-modal';
        modal.setAttribute('aria-label', 'Profile photo preview');
        const box = document.createElement('div');
        box.className = 'ceo-photo-preview-box';
        const fullImg = document.createElement('img');
        fullImg.src = img.src;
        fullImg.alt = fullNameEl.textContent || 'Profile photo';
        activePreviewImg = fullImg;
        const closePreview = document.createElement('button');
        closePreview.type = 'button';
        closePreview.className = 'ceo-photo-preview-close';
        closePreview.setAttribute('aria-label', 'Close photo preview');
        closePreview.textContent = '×';
        const previewActions = document.createElement('div');
        previewActions.className = 'ceo-photo-preview-actions';
        const previewUploadBtn = document.createElement('button');
        previewUploadBtn.type = 'button';
        previewUploadBtn.className = 'ceo-photo-preview-upload';
        previewUploadBtn.textContent = 'Upload photo';
        activePreviewUploadBtn = previewUploadBtn;
        previewUploadBtn.addEventListener('click', () => {
            photoStatus.hidden = true;
            photoInput.click();
        });
        previewActions.append(previewUploadBtn);
        function cleanup() {
            activePreviewImg = null;
            activePreviewUploadBtn = null;
            modal.close();
            modal.remove();
        }
        closePreview.addEventListener('click', cleanup);
        modal.addEventListener('cancel', (e) => {
            e.preventDefault();
            cleanup();
        });
        modal.addEventListener('click', (e) => {
            if (e.target === modal) cleanup();
        });
        box.append(fullImg, closePreview, previewActions);
        modal.append(box);
        document.body.append(modal);
        modal.showModal();
        closePreview.focus();
    });
    const photoInput = document.createElement('input');
    photoInput.type = 'file';
    photoInput.accept = '.jpg,.jpeg,.png,image/jpeg,image/png';
    photoInput.hidden = true;
    const photoUploadBtn = document.createElement('button');
    photoUploadBtn.type = 'button';
    photoUploadBtn.className = 'ceo-profile-photo-btn';
    photoUploadBtn.textContent = 'Upload photo';
    const photoStatus = document.createElement('p');
    photoStatus.className = 'ceo-profile-photo-status';
    photoStatus.hidden = true;
    photoWrap.append(photoBox, photoInput, photoUploadBtn, photoStatus);

    photoUploadBtn.addEventListener('click', () => {
        photoStatus.hidden = true;
        photoInput.click();
    });
    photoInput.addEventListener('change', async () => {
        photoStatus.hidden = true;
        const file = photoInput.files && photoInput.files[0];
        if (!file) return;
        const lower = (file.name || '').toLowerCase();
        const validExt = /\.(jpe?g|png)$/.test(lower) && !lower.includes('.php');
        const validMime = file.type === 'image/jpeg' || file.type === 'image/png';
        if (!validExt || !validMime) {
            photoInput.value = '';
            photoStatus.textContent = 'Only JPG, JPEG, or PNG allowed.';
            photoStatus.hidden = false;
            notifySwal('Only JPG, JPEG, or PNG allowed.', true);
            return;
        }
        const authToken = sessionStorage.getItem('ibs-token');
        if (!authToken) return;
        photoUploadBtn.disabled = true;
        photoUploadBtn.textContent = 'Uploading…';
        if (activePreviewUploadBtn) {
            activePreviewUploadBtn.disabled = true;
            activePreviewUploadBtn.textContent = 'Uploading…';
        }
        try {
            const fd = new FormData();
            fd.append('photo', file);
            const res = await fetch(new URL('/api/admin/ceo/photo.php', window.location.origin), {
                method: 'POST',
                headers: {
                    'Accept': 'application/json',
                    'Authorization': `Bearer ${authToken}`
                },
                body: fd
            });
            const data = await res.json().catch(() => ({}));
            if (!res.ok) {
                throw new Error(data.message || data.error || `Upload failed (${res.status}).`);
            }
            if (data.user) {
                const u = data.user;
                const full = [u.first_name, u.middle_name, u.last_name].filter(Boolean).join(' ');
                applyName(full || userSpan.textContent, u);
                if (activePreviewImg && u.photo_path) {
                    activePreviewImg.src = u.photo_path.startsWith('uploads/') ? `/api/${u.photo_path}` : `/${u.photo_path}`;
                }
            }
            window.dispatchEvent(new CustomEvent('ibs:drawer-profile-updated', { detail: { user: data.user || currentUser } }));
            notifySwal('Profile photo updated.');
        } catch (err) {
            photoStatus.textContent = err.message || 'Upload failed.';
            photoStatus.hidden = false;
            notifySwal(err.message || 'Upload failed.', true);
        } finally {
            photoInput.value = '';
            photoUploadBtn.disabled = false;
            photoUploadBtn.textContent = 'Upload photo';
            if (activePreviewUploadBtn) {
                activePreviewUploadBtn.disabled = false;
                activePreviewUploadBtn.textContent = 'Upload photo';
            }
        }
    });

    const meta = document.createElement('div');
    meta.className = 'ceo-profile-meta';
    const roleEl = document.createElement('div');
    roleEl.className = 'ceo-profile-role';
    roleEl.textContent = 'CEO';
    const fullNameEl = document.createElement('div');
    fullNameEl.className = 'ceo-profile-name';
    fullNameEl.textContent = 'Loading account…';
    const emailEl = document.createElement('div');
    emailEl.className = 'ceo-profile-detail';
    const phoneEl = document.createElement('div');
    phoneEl.className = 'ceo-profile-detail';
    const addressEl = document.createElement('div');
    addressEl.className = 'ceo-profile-detail';
    meta.append(roleEl, fullNameEl, emailEl, phoneEl, addressEl);
    card.append(photoWrap, meta);

    const divider1 = document.createElement('hr');
    divider1.className = 'ceo-profile-divider';

    const menu = document.createElement('nav');
    menu.className = 'ceo-profile-menu';
    menu.setAttribute('aria-label', 'Profile navigation');

    let currentUser = null;

    // Account Info expandable row
    const infoBtn = document.createElement('button');
    infoBtn.type = 'button';
    infoBtn.className = 'ceo-profile-item';
    infoBtn.setAttribute('aria-expanded', 'false');
    infoBtn.append(
        svgIcon(['M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2', 'M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z']),
        document.createTextNode('Account Info')
    );
    const chev = svgIcon(['M6 9l6 6 6-6']);
    chev.classList.add('ceo-profile-item-chev');
    infoBtn.append(chev);

    const infoPanel = document.createElement('div');
    infoPanel.className = 'ceo-profile-info-panel';
    infoPanel.hidden = true;

    async function postCeoApi(path, payload) {
        const authToken = sessionStorage.getItem('ibs-token');
        if (!authToken) {
            throw new Error('Your session expired. Please sign in again.');
        }
        const res = await fetch(new URL(path, window.location.origin), {
            method: 'POST',
            headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${authToken}`
            },
            body: JSON.stringify(payload)
        });
        const data = await res.json().catch(() => ({}));
        if (!res.ok) {
            throw new Error(data.message || data.error || `Request failed (${res.status}).`);
        }
        return data;
    }

    infoBtn.addEventListener('click', () => {
        const opening = infoPanel.hidden;
        infoBtn.setAttribute('aria-expanded', String(opening));
        infoPanel.hidden = !opening;
    });
    menu.append(infoBtn, infoPanel);

    function createField(id, labelText, type = 'text', required = false) {
        const wrap = document.createElement('div');
        wrap.className = 'ceo-profile-edit-field';
        const label = document.createElement('label');
        label.htmlFor = id;
        label.textContent = required ? `${labelText} *` : labelText;
        const input = document.createElement('input');
        input.id = id;
        input.type = type;
        input.required = required;
        wrap.append(label, input);
        return { wrap, input };
    }

    // Edit Profile button (Login PIN first -> Edit Profile modal)
    const editBtn = document.createElement('button');
    editBtn.type = 'button';
    editBtn.className = 'ceo-profile-item';
    editBtn.append(
        svgIcon(['M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7', 'M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z']),
        document.createTextNode('Edit Profile')
    );
    editBtn.addEventListener('click', () => {
        openPinThenStepModal({
            pinType: 'login',
            step2Title: 'Edit Profile',
            step2Desc: 'Update your profile details below.',
            buildStep2(verifiedLoginPin, closeModal) {
                const form = document.createElement('form');
                form.className = 'ceo-profile-edit-form';
                form.style.margin = '0';

                const nameRow = document.createElement('div');
                nameRow.className = 'ceo-profile-edit-grid';
                const firstField = createField('ceo-modal-first-name', 'First Name', 'text', true);
                const lastField = createField('ceo-modal-last-name', 'Last Name', 'text', true);
                nameRow.append(firstField.wrap, lastField.wrap);

                const middleField = createField('ceo-modal-middle-name', 'Middle Name', 'text', false);
                const emailField = createField('ceo-modal-email', 'Email', 'email', true);
                const contactRow = document.createElement('div');
                contactRow.className = 'ceo-profile-edit-grid';
                const phoneField = createField('ceo-modal-phone', 'Phone', 'tel', false);
                const birthField = createField('ceo-modal-birthdate', 'Birthdate', 'date', false);
                contactRow.append(phoneField.wrap, birthField.wrap);
                const addressField = createField('ceo-modal-address', 'Address', 'text', false);

                if (currentUser) {
                    firstField.input.value = currentUser.first_name || '';
                    middleField.input.value = currentUser.middle_name || '';
                    lastField.input.value = currentUser.last_name || '';
                    emailField.input.value = currentUser.email || '';
                    phoneField.input.value = currentUser.phone || '';
                    addressField.input.value = currentUser.address || '';
                    birthField.input.value = currentUser.birthdate || '';
                }

                const status = document.createElement('p');
                status.className = 'ceo-profile-edit-status';
                status.hidden = true;

                const saveBtn = document.createElement('button');
                saveBtn.type = 'submit';
                saveBtn.className = 'ceo-pin-done-btn';
                saveBtn.textContent = 'Save Changes';

                form.append(nameRow, middleField.wrap, emailField.wrap, contactRow, addressField.wrap, status, saveBtn);
                queueMicrotask(() => firstField.input.focus());

                form.addEventListener('submit', async (e) => {
                    e.preventDefault();
                    status.hidden = true;
                    saveBtn.disabled = true;
                    saveBtn.textContent = 'Saving…';
                    try {
                        const data = await postCeoApi('/api/admin/ceo/profile.php', {
                            first_name: firstField.input.value.trim(),
                            middle_name: middleField.input.value.trim(),
                            last_name: lastField.input.value.trim(),
                            email: emailField.input.value.trim(),
                            phone: phoneField.input.value.trim(),
                            address: addressField.input.value.trim(),
                            birthdate: birthField.input.value.trim(),
                            login_pin: verifiedLoginPin
                        });
                        if (data.user) {
                            const u = data.user;
                            const full = [u.first_name, u.middle_name, u.last_name].filter(Boolean).join(' ');
                            userSpan.textContent = `${u.first_name} ${u.last_name}`.trim();
                            applyName(full, u);
                        }
                        closeModal();
                        window.dispatchEvent(new CustomEvent('ibs:drawer-profile-updated', { detail: { user: data.user || currentUser } }));
                        notifySwal('Profile updated.');
                    } catch (err) {
                        status.className = 'ceo-profile-edit-status error';
                        status.textContent = err.message || 'Could not update profile.';
                        status.hidden = false;
                        notifySwal(err.message || 'Could not update profile.', true);
                    } finally {
                        saveBtn.disabled = false;
                        saveBtn.textContent = 'Save Changes';
                    }
                });
                return form;
            }
        });
    });
    menu.append(editBtn);

    function openPinThenStepModal({ pinType, step2Title, step2Desc, buildStep2 }) {
        const isDebit = pinType === 'debit';
        const modal = document.createElement('dialog');
        modal.className = 'ceo-pin-modal';
        modal.setAttribute('aria-labelledby', 'ceo-pin-modal-title');

        const closeX = document.createElement('button');
        closeX.type = 'button';
        closeX.className = 'ceo-pin-modal-close';
        closeX.setAttribute('aria-label', 'Close');
        closeX.textContent = '×';

        const heading = document.createElement('h3');
        heading.id = 'ceo-pin-modal-title';
        heading.className = 'ceo-pin-modal-title';
        heading.textContent = isDebit ? 'Debit PIN Verification' : 'Login PIN Verification';

        const desc = document.createElement('p');
        desc.className = 'ceo-pin-modal-desc';
        desc.textContent = isDebit
            ? 'Enter your 6-digit debit PIN to verify your identity and proceed securely.'
            : 'Enter your 6-digit login PIN to verify your identity and proceed securely.';

        const bodyHost = document.createElement('div');

        const digitsRow = document.createElement('div');
        digitsRow.className = 'ceo-pin-digits';
        const inputs = [];
        let isVerifying = false;

        function maybeAutoSubmit() {
            if (isVerifying) return;
            const pin = inputs.map((el) => el.value).join('');
            if (/^\d{6}$/.test(pin)) submitPin();
        }

        for (let i = 0; i < 6; i += 1) {
            const box = document.createElement('input');
            box.type = 'text';
            box.className = 'ceo-pin-digit';
            box.maxLength = 1;
            box.setAttribute('inputmode', 'numeric');
            box.setAttribute('autocomplete', 'one-time-code');
            box.setAttribute('aria-label', `${isDebit ? 'Debit' : 'Login'} PIN digit ${i + 1}`);
            box.addEventListener('input', () => {
                const digits = box.value.replace(/\D/g, '');
                if (digits.length > 1) {
                    digits.slice(0, 6).split('').forEach((d, idx) => {
                        if (inputs[idx]) inputs[idx].value = d;
                    });
                    inputs[Math.min(digits.length, 5)].focus();
                    maybeAutoSubmit();
                    return;
                }
                box.value = digits;
                if (digits && i < 5) inputs[i + 1].focus();
                maybeAutoSubmit();
            });
            box.addEventListener('keydown', (e) => {
                if (e.key === 'Backspace' && !box.value && i > 0) {
                    inputs[i - 1].focus();
                    inputs[i - 1].value = '';
                } else if (e.key === 'ArrowLeft' && i > 0) {
                    inputs[i - 1].focus();
                } else if (e.key === 'ArrowRight' && i < 5) {
                    inputs[i + 1].focus();
                }
            });
            box.addEventListener('paste', (e) => {
                e.preventDefault();
                const pasted = (e.clipboardData?.getData('text') || '').replace(/\D/g, '').slice(0, 6);
                if (!pasted) return;
                pasted.split('').forEach((d, idx) => {
                    if (inputs[idx]) inputs[idx].value = d;
                });
                inputs[Math.min(pasted.length, 5)].focus();
                maybeAutoSubmit();
            });
            inputs.push(box);
            digitsRow.append(box);
        }

        const warning = document.createElement('p');
        warning.className = 'ceo-pin-warning';
        warning.append(
            svgIcon(['M5 11h14v10H5z', 'M8 11V7a4 4 0 0 1 8 0v4']),
            document.createTextNode('Never share your PIN with anyone.')
        );

        const errEl = document.createElement('p');
        errEl.className = 'ceo-pin-error';
        errEl.hidden = true;

        const doneBtn = document.createElement('button');
        doneBtn.type = 'submit';
        doneBtn.className = 'ceo-pin-done-btn';
        doneBtn.textContent = 'Done';

        const step1Form = document.createElement('form');
        step1Form.append(digitsRow, warning, errEl, doneBtn);
        bodyHost.append(step1Form);

        function cleanup() {
            modal.close();
            modal.remove();
        }

        closeX.addEventListener('click', cleanup);
        modal.addEventListener('cancel', (e) => {
            e.preventDefault();
            cleanup();
        });
        modal.addEventListener('click', (e) => {
            if (e.target === modal) cleanup();
        });

        async function submitPin() {
            if (isVerifying) return;
            errEl.hidden = true;
            const pin = inputs.map((el) => el.value).join('');
            if (!/^\d{6}$/.test(pin)) {
                errEl.textContent = `Please enter all 6 digits of your ${isDebit ? 'Debit' : 'Login'} PIN.`;
                errEl.hidden = false;
                (inputs.find((el) => !el.value) || inputs[0]).focus();
                return;
            }
            isVerifying = true;
            doneBtn.disabled = true;
            doneBtn.textContent = 'Verifying…';
            try {
                await postCeoApi('/api/admin/ceo/verify-pin.php', { pin_type: pinType, pin });
                heading.textContent = step2Title;
                desc.textContent = step2Desc;
                const step2Node = buildStep2(pin, cleanup);
                bodyHost.replaceChildren(step2Node);
            } catch (err) {
                errEl.textContent = err.message || 'Verification failed.';
                errEl.hidden = false;
                inputs.forEach((el) => { el.value = ''; });
                inputs[0].focus();
            } finally {
                isVerifying = false;
                doneBtn.disabled = false;
                doneBtn.textContent = 'Done';
            }
        }

        step1Form.addEventListener('submit', (e) => {
            e.preventDefault();
            submitPin();
        });

        modal.append(closeX, heading, desc, bodyHost);
        document.body.append(modal);
        modal.showModal();
        inputs[0].focus();
    }

    // Change Username button (Login PIN -> New Username modal)
    const usernameBtn = document.createElement('button');
    usernameBtn.type = 'button';
    usernameBtn.className = 'ceo-profile-item';
    usernameBtn.append(
        svgIcon(['M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2', 'M8.5 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z', 'M19.4 15a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3z']),
        document.createTextNode('Change Username')
    );
    usernameBtn.addEventListener('click', () => {
        openPinThenStepModal({
            pinType: 'login',
            step2Title: 'Change Username',
            step2Desc: 'Enter your new username below.',
            buildStep2(verifiedLoginPin, closeModal) {
                const form = document.createElement('form');
                form.className = 'ceo-profile-edit-form';
                form.style.margin = '0';
                const field = createField('ceo-modal-username', 'New Username', 'text', true);
                field.input.placeholder = 'e.g. ceo.admin';
                field.input.value = (currentUser && currentUser.username) || '';
                const status = document.createElement('p');
                status.className = 'ceo-profile-edit-status';
                status.hidden = true;
                const saveBtn = document.createElement('button');
                saveBtn.type = 'submit';
                saveBtn.className = 'ceo-pin-done-btn';
                saveBtn.textContent = 'Save Username';
                form.append(field.wrap, status, saveBtn);
                queueMicrotask(() => field.input.focus());
                form.addEventListener('submit', async (e) => {
                    e.preventDefault();
                    status.hidden = true;
                    saveBtn.disabled = true;
                    saveBtn.textContent = 'Saving…';
                    try {
                        const data = await postCeoApi('/api/admin/ceo/username.php', {
                            username: field.input.value.trim(),
                            login_pin: verifiedLoginPin
                        });
                        if (data.user) {
                            const u = data.user;
                            const full = [u.first_name, u.middle_name, u.last_name].filter(Boolean).join(' ');
                            applyName(full, u);
                        }
                        closeModal();
                        window.dispatchEvent(new CustomEvent('ibs:drawer-profile-updated', { detail: { user: data.user || currentUser } }));
                        notifySwal('Username updated.');
                    } catch (err) {
                        status.className = 'ceo-profile-edit-status error';
                        status.textContent = err.message || 'Could not update username.';
                        status.hidden = false;
                        notifySwal(err.message || 'Could not update username.', true);
                    } finally {
                        saveBtn.disabled = false;
                        saveBtn.textContent = 'Save Username';
                    }
                });
                return form;
            }
        });
    });
    menu.append(usernameBtn);

    // Change Login PIN button (Debit PIN -> New Login PIN modal)
    const loginPinBtn = document.createElement('button');
    loginPinBtn.type = 'button';
    loginPinBtn.className = 'ceo-profile-item';
    loginPinBtn.append(
        svgIcon(['M5 11h14v10H5z', 'M8 11V7a4 4 0 0 1 8 0v4']),
        document.createTextNode('Change Login PIN')
    );
    loginPinBtn.addEventListener('click', () => {
        openPinThenStepModal({
            pinType: 'debit',
            step2Title: 'Change Login PIN',
            step2Desc: 'Enter your current Login PIN and your new 6-digit Login PIN.',
            buildStep2(verifiedDebitPin, closeModal) {
                const form = document.createElement('form');
                form.className = 'ceo-profile-edit-form';
                form.style.margin = '0';
                const f0 = createField('ceo-modal-current-login-pin', 'Current 6-digit Login PIN', 'text', true);
                f0.input.maxLength = 6;
                f0.input.setAttribute('inputmode', 'numeric');
                const f1 = createField('ceo-modal-new-login-pin', 'New 6-digit Login PIN', 'text', true);
                f1.input.maxLength = 6;
                f1.input.setAttribute('inputmode', 'numeric');
                const f2 = createField('ceo-modal-confirm-login-pin', 'Confirm New Login PIN', 'text', true);
                f2.input.maxLength = 6;
                f2.input.setAttribute('inputmode', 'numeric');
                const status = document.createElement('p');
                status.className = 'ceo-profile-edit-status';
                status.hidden = true;
                const saveBtn = document.createElement('button');
                saveBtn.type = 'submit';
                saveBtn.className = 'ceo-pin-done-btn';
                saveBtn.textContent = 'Save Login PIN';
                form.append(f0.wrap, f1.wrap, f2.wrap, status, saveBtn);
                queueMicrotask(() => f0.input.focus());
                form.addEventListener('submit', async (e) => {
                    e.preventDefault();
                    status.hidden = true;
                    const currentPin = f0.input.value.trim();
                    const nextPin = f1.input.value.trim();
                    const confirmPin = f2.input.value.trim();
                    if (!/^\d{6}$/.test(currentPin)) {
                        status.className = 'ceo-profile-edit-status error';
                        status.textContent = 'Current Login PIN must be exactly 6 digits.';
                        status.hidden = false;
                        return;
                    }
                    if (!/^\d{6}$/.test(nextPin)) {
                        status.className = 'ceo-profile-edit-status error';
                        status.textContent = 'New Login PIN must be exactly 6 digits.';
                        status.hidden = false;
                        return;
                    }
                    if (nextPin !== confirmPin) {
                        status.className = 'ceo-profile-edit-status error';
                        status.textContent = 'New Login PIN and confirmation do not match.';
                        status.hidden = false;
                        return;
                    }
                    saveBtn.disabled = true;
                    saveBtn.textContent = 'Saving…';
                    try {
                        await postCeoApi('/api/admin/ceo/login-pin.php', {
                            current_login_pin: currentPin,
                            new_login_pin: nextPin,
                            confirm_login_pin: confirmPin,
                            debit_pin: verifiedDebitPin
                        });
                        closeModal();
                        window.dispatchEvent(new CustomEvent('ibs:drawer-profile-updated'));
                        notifySwal('Login PIN updated.');
                    } catch (err) {
                        status.className = 'ceo-profile-edit-status error';
                        status.textContent = err.message || 'Could not update Login PIN.';
                        status.hidden = false;
                        notifySwal(err.message || 'Could not update Login PIN.', true);
                    } finally {
                        saveBtn.disabled = false;
                        saveBtn.textContent = 'Save Login PIN';
                    }
                });
                return form;
            }
        });
    });
    menu.append(loginPinBtn);

    // Change Debit PIN button (Login PIN -> New Debit PIN modal)
    const debitPinBtn = document.createElement('button');
    debitPinBtn.type = 'button';
    debitPinBtn.className = 'ceo-profile-item';
    debitPinBtn.append(
        svgIcon(['M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z', 'M9 12l2 2 4-4']),
        document.createTextNode('Change Debit PIN')
    );
    debitPinBtn.addEventListener('click', () => {
        openPinThenStepModal({
            pinType: 'login',
            step2Title: 'Change Debit PIN',
            step2Desc: 'Enter your current Debit PIN and your new 6-digit Debit PIN.',
            buildStep2(verifiedLoginPin, closeModal) {
                const form = document.createElement('form');
                form.className = 'ceo-profile-edit-form';
                form.style.margin = '0';
                const f0 = createField('ceo-modal-current-debit-pin', 'Current 6-digit Debit PIN', 'text', true);
                f0.input.maxLength = 6;
                f0.input.setAttribute('inputmode', 'numeric');
                const f1 = createField('ceo-modal-new-debit-pin', 'New 6-digit Debit PIN', 'text', true);
                f1.input.maxLength = 6;
                f1.input.setAttribute('inputmode', 'numeric');
                const f2 = createField('ceo-modal-confirm-debit-pin', 'Confirm New Debit PIN', 'text', true);
                f2.input.maxLength = 6;
                f2.input.setAttribute('inputmode', 'numeric');
                const status = document.createElement('p');
                status.className = 'ceo-profile-edit-status';
                status.hidden = true;
                const saveBtn = document.createElement('button');
                saveBtn.type = 'submit';
                saveBtn.className = 'ceo-pin-done-btn';
                saveBtn.textContent = 'Save Debit PIN';
                form.append(f0.wrap, f1.wrap, f2.wrap, status, saveBtn);
                queueMicrotask(() => f0.input.focus());
                form.addEventListener('submit', async (e) => {
                    e.preventDefault();
                    status.hidden = true;
                    const currentPin = f0.input.value.trim();
                    const nextPin = f1.input.value.trim();
                    const confirmPin = f2.input.value.trim();
                    if (!/^\d{6}$/.test(currentPin)) {
                        status.className = 'ceo-profile-edit-status error';
                        status.textContent = 'Current Debit PIN must be exactly 6 digits.';
                        status.hidden = false;
                        return;
                    }
                    if (!/^\d{6}$/.test(nextPin)) {
                        status.className = 'ceo-profile-edit-status error';
                        status.textContent = 'New Debit PIN must be exactly 6 digits.';
                        status.hidden = false;
                        return;
                    }
                    if (nextPin !== confirmPin) {
                        status.className = 'ceo-profile-edit-status error';
                        status.textContent = 'New Debit PIN and confirmation do not match.';
                        status.hidden = false;
                        return;
                    }
                    saveBtn.disabled = true;
                    saveBtn.textContent = 'Saving…';
                    try {
                        await postCeoApi('/api/admin/ceo/debit-pin.php', {
                            current_debit_pin: currentPin,
                            new_debit_pin: nextPin,
                            confirm_debit_pin: confirmPin,
                            login_pin: verifiedLoginPin
                        });
                        closeModal();
                        window.dispatchEvent(new CustomEvent('ibs:drawer-profile-updated'));
                        notifySwal('Debit PIN updated.');
                    } catch (err) {
                        status.className = 'ceo-profile-edit-status error';
                        status.textContent = err.message || 'Could not update Debit PIN.';
                        status.hidden = false;
                        notifySwal(err.message || 'Could not update Debit PIN.', true);
                    } finally {
                        saveBtn.disabled = false;
                        saveBtn.textContent = 'Save Debit PIN';
                    }
                });
                return form;
            }
        });
    });
    menu.append(debitPinBtn);

    if (navSwitch) {
        const sidebarBtn = navSwitch.querySelector('[data-nav-layout="sidebar"]');
        const headerBtn = navSwitch.querySelector('[data-nav-layout="header"]');
        if (sidebarBtn) {
            sidebarBtn.replaceChildren(
                svgIcon(['M3 4h18v16H3z', 'M9 4v16']),
                document.createTextNode('Sidebar')
            );
        }
        if (headerBtn) {
            headerBtn.replaceChildren(
                svgIcon(['M3 4h18v16H3z', 'M3 9h18']),
                document.createTextNode('Header')
            );
        }
        const switchRow = document.createElement('div');
        switchRow.className = 'ceo-profile-switch-row';
        const switchLabel = document.createElement('span');
        switchLabel.className = 'ceo-profile-switch-label';
        switchLabel.append(
            svgIcon(['M3 5h18v14H3z', 'M9 5v14']),
            document.createTextNode('Navigation Layout')
        );
        switchRow.append(switchLabel, navSwitch);
        menu.append(switchRow);
    }

    body.append(card, divider1, menu);

    // Move existing #ceo-sign-out button into drawer footer and restyle as Logout button
    const footer = document.createElement('div');
    footer.className = 'ceo-profile-footer';
    signOutBtn.className = 'ceo-logout-btn';
    signOutBtn.replaceChildren(
        svgIcon(['M19 12H5', 'M12 19l-7-7 7-7']),
        document.createTextNode('Logout')
    );
    footer.append(signOutBtn);

    drawer.append(header, body, footer);
    document.body.append(backdrop, drawer);

    function openDrawer() {
        backdrop.hidden = false;
        drawer.hidden = false;
        requestAnimationFrame(() => {
            backdrop.classList.add('open');
            drawer.classList.add('open');
        });
        trigger.setAttribute('aria-expanded', 'true');
        closeBtn.focus();
    }

    function closeDrawer() {
        backdrop.classList.remove('open');
        drawer.classList.remove('open');
        trigger.setAttribute('aria-expanded', 'false');
        window.setTimeout(() => {
            if (!drawer.classList.contains('open')) {
                backdrop.hidden = true;
                drawer.hidden = true;
            }
        }, 210);
    }

    trigger.addEventListener('click', openDrawer);
    closeBtn.addEventListener('click', closeDrawer);
    backdrop.addEventListener('click', closeDrawer);
    signOutBtn.addEventListener('click', closeDrawer);
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && !drawer.hidden) closeDrawer();
    });

    function setAvatar(container, photoPath, initial) {
        if (photoPath) {
            const img = document.createElement('img');
            if (photoPath.startsWith('/') || photoPath.startsWith('http')) {
                img.src = photoPath;
            } else if (photoPath.startsWith('uploads/')) {
                img.src = `/api/${photoPath}`;
            } else {
                img.src = `/${photoPath}`;
            }
            img.alt = '';
            img.addEventListener('error', () => {
                container.classList.remove('has-photo');
                container.removeAttribute('title');
                container.textContent = initial;
            });
            container.classList.add('has-photo');
            container.title = 'Click to preview photo';
            container.replaceChildren(img);
        } else {
            container.classList.remove('has-photo');
            container.removeAttribute('title');
            container.textContent = initial;
        }
    }

    function applyName(fullName, user) {
        const clean = (fullName || '').trim();
        if (!clean || clean === 'Loading account…') return;
        const first = user && user.first_name ? String(user.first_name).trim() : clean.split(/\s+/)[0];
        const initial = (first[0] || 'C').toUpperCase();
        firstNameEl.textContent = first;
        const verifiedBadge = document.createElement('span');
        verifiedBadge.className = 'ceo-verified-badge';
        verifiedBadge.title = 'Verified account';
        verifiedBadge.setAttribute('aria-label', 'Verified');
        const sealSvg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        sealSvg.setAttribute('viewBox', '0 0 24 24');
        sealSvg.setAttribute('aria-hidden', 'true');
        const sealPath = document.createElementNS('http://www.w3.org/2000/svg', 'path');
        sealPath.setAttribute('fill', '#16a34a');
        sealPath.setAttribute('d', 'M12 1.5l2.38 1.65 2.86-.41 1.07 2.68 2.68 1.07-.41 2.86L22.5 12l-1.65 2.38.41 2.86-2.68 1.07-1.07 2.68-2.86-.41L12 22.5l-2.38-1.65-2.86.41-1.07-2.68-2.68-1.07.41-2.86L1.5 12l1.65-2.38-.41-2.86 2.68-1.07 1.07-2.68 2.86.41L12 1.5z');
        const checkPath = document.createElementNS('http://www.w3.org/2000/svg', 'path');
        checkPath.setAttribute('fill', 'none');
        checkPath.setAttribute('stroke', '#ffffff');
        checkPath.setAttribute('stroke-width', '2.5');
        checkPath.setAttribute('stroke-linecap', 'round');
        checkPath.setAttribute('stroke-linejoin', 'round');
        checkPath.setAttribute('d', 'M8.5 12.2l2.3 2.3 4.8-5');
        sealSvg.append(sealPath, checkPath);
        verifiedBadge.append(sealSvg);
        const activeUser = user || currentUser;
        const isCeo = activeUser ? activeUser.role === 'CEO' : (roleEl.textContent.trim() === 'CEO');
        if (isCeo) {
            fullNameEl.replaceChildren(document.createTextNode(clean), verifiedBadge);
        } else {
            fullNameEl.replaceChildren(document.createTextNode(clean));
        }
        setAvatar(avatarBtn, activeUser && activeUser.photo_path, initial);
        setAvatar(photoBox, activeUser && activeUser.photo_path, initial);
        photoUploadBtn.hidden = Boolean(activeUser && activeUser.photo_path);

        if (activeUser) {
            currentUser = activeUser;
            roleEl.textContent = activeUser.role || 'CEO';
            const visibleEmail = activeUser.email && !String(activeUser.email).endsWith('@users.ibs-rides.local')
                ? activeUser.email
                : '';
            emailEl.textContent = visibleEmail;
            emailEl.hidden = !visibleEmail;
            phoneEl.textContent = activeUser.phone || '';
            addressEl.textContent = activeUser.address || '';

            const rows = [
                ['Account ID', activeUser.account_id ? `#${activeUser.account_id}` : null],
                ['Username', activeUser.username || null],
                ['Role', activeUser.role || 'CEO'],
                ['Account Name', clean || null],
                ['Phone', activeUser.phone || null],
                ['Address', activeUser.address || null]
            ].filter(([, val]) => Boolean(val));
            infoPanel.replaceChildren(...rows.map(([label, val]) => {
                const row = document.createElement('div');
                row.className = 'ceo-profile-info-row';
                const k = document.createElement('span');
                k.textContent = label;
                const v = document.createElement('strong');
                v.textContent = String(val);
                row.append(k, v);
                return row;
            }));
        }
    }

    applyName(userSpan.textContent);
    const observer = new MutationObserver(() => applyName(userSpan.textContent));
    observer.observe(userSpan, { childList: true, characterData: true, subtree: true });

    function refreshProfile() {
        const token = sessionStorage.getItem('ibs-token');
        if (!token) return;
        fetch(new URL('/api/auth/me.php', window.location.origin), {
            headers: {
                'Accept': 'application/json',
                'Authorization': `Bearer ${token}`
            }
        })
            .then((res) => (res.ok ? res.json() : null))
            .then((data) => {
                if (!data || !data.user) return;
                const u = data.user;
                currentUser = u;
                const full = [u.first_name, u.middle_name, u.last_name].filter(Boolean).join(' ');
                if (userSpan) userSpan.textContent = `${u.first_name || ''} ${u.last_name || ''}`.trim() || userSpan.textContent;
                applyName(full || userSpan.textContent, u);
            })
            .catch(() => {});
    }

    refreshProfile();
    window.addEventListener('ibs:profile-updated', refreshProfile);
})();
