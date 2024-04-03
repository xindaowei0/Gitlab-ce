import Vue from 'vue';
import SessionWarningModal from './components/session_warning_modal.vue';
import SessionWarningBanner from './components/session_warning_banner.vue';
import SessionLogoutModal from './components/session_logout_modal.vue';

export const initSessionLogoutWarningModal = () => {
	const re = document.getElementById('js-expire-session-warning');

	if (!re) return;

	const sessionTimeout = re.expire_session_time;
	const signInPath = re.sign_out_link
	// Warn 5 minutes in advance
	let sessionTimeoutInterval = sessionTimeout - 5*60;
	let sessionTimeoutWarning = sessionTimeoutInterval;
	if (sessionTimeoutInterval < 0) {
			// Session timeout is less than five minutes, warn immediately
			sessionTimeoutInterval = 0;
			sessionTimeoutWarning = sessionTimeout;
	}
	let modal = null;
	setTimeout(() => {
		if (modal) {
			return;
		}
		const el = document.createElement('div');
		re.appendChild(el)
		modal = new Vue({el, render: (createElement) => createElement(SessionWarningModal, {
					sessionDurationRemaining: sessionTimeoutWarning,
					signInPath: signInPath
				})
		});
	}, sessionTimeoutInterval * 1000)
	initSessionWarningBanner(sessionTimeoutWarning, signInPath);
	initSessionLogoutModal(signInPath);
}

const initSessionWarningBanner = ({
	sessionTimeoutWarning,
	signInPath
}) => {
	return new Vue({functional: true,
		render: (createElement) =>
			createElement(SessionWarningBanner, {
				sessionDurationRemaining: sessionTimeoutWarning,
				signInPath: signInPath
			}),
	}).mount$();
}

const initSessionLogoutModal = () => {
	return new Vue({functional: true,
		render: (createElement) =>
			createElement(SessionLogoutModal, {
				signInPath: signInPath
			}),
	}).mount$();
}
