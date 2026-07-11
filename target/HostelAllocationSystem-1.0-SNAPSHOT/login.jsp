<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Hostello - Login</title>
        <script src="https://cdn.tailwindcss.com"></script>
    </head>

    <body
        class="bg-gradient-to-br from-slate-50 to-gray-100 text-slate-800 font-sans min-h-screen flex items-center justify-center p-4">

        <div class="w-full max-w-sm p-6 sm:p-8 bg-white border border-gray-200 rounded-xl shadow-lg">
            <div class="text-center mb-8">
                <h1 class="text-3xl font-bold tracking-tight text-slate-900">Hostello.</h1>
                <p class="text-gray-500 text-sm mt-1">Your home away from home.</p>
            </div>

            <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
            <script>
            const swalConfig = {
                timer: 5000,
                showConfirmButton: false,
                timerProgressBar: true,
                backdrop: 'rgba(15, 23, 42, 0.5)',
                customClass: {
                    popup: 'rounded-2xl shadow-xl border border-gray-200 max-w-sm p-7',
                    title: 'text-lg font-bold text-slate-900',
                    htmlContainer: 'text-sm text-gray-500 mt-2'
                }
            };

            <% String error=request.getParameter("error"); if(error !=null) { %>
                Swal.fire({
                    ...swalConfig,
                    icon: 'error',
                    title: 'Oops...',
                    text: 'Username or Password Invalid!'
                });
            <% } %>
            <% String msg=request.getParameter("msg"); if(msg !=null && msg.equals("registered")) { %>
                Swal.fire({
                    ...swalConfig,
                    icon: 'success',
                    title: 'Success!',
                    text: 'Registration successful! Please login to continue.'
                });
            <% } %>
            </script>

                            <form action="login" method="post" class="space-y-4">
                                <div>
                                    <label class="block text-sm font-medium text-gray-700 mb-1.5">Username or
                                        Email</label>
                                    <input type="text" name="username" required placeholder="Enter username or email"
                                        class="w-full border border-gray-300 rounded-lg px-3 py-2.5 focus:outline-none focus:border-slate-800 focus:ring-2 focus:ring-slate-800/10 transition">
                                </div>
                                <div>
                                    <label class="block text-sm font-medium text-gray-700 mb-1.5">Password</label>
                                    <div class="relative">
                                        <input type="password" name="password" id="loginPassword" required
                                            class="w-full border border-gray-300 rounded-lg px-3 py-2.5 pr-10 focus:outline-none focus:border-slate-800 focus:ring-2 focus:ring-slate-800/10 transition">
                                        <button type="button" onclick="toggleLoginPassword()"
                                            class="absolute right-3 top-1/2 -translate-y-1/2 text-gray-500 hover:text-gray-700 focus:outline-none">
                                            <svg id="loginEyeIcon" class="w-5 h-5" fill="none" stroke="currentColor"
                                                viewBox="0 0 24 24">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                                    d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                                    d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
                                            </svg>
                                        </button>
                                    </div>
                                </div>

                                <script>
                                    function toggleLoginPassword() {
                                        const passwordInput = document.getElementById('loginPassword');
                                        const eyeIcon = document.getElementById('loginEyeIcon');

                                        if (passwordInput.type === 'password') {
                                            passwordInput.type = 'text';
                                            eyeIcon.innerHTML = '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13.875 18.825A10.05 10.05 0 0112 19c-4.478 0-8.268-2.943-9.543-7a9.97 9.97 0 011.563-3.029m5.858.908a3 3 0 114.243 4.243M9.878 9.878l4.242 4.242M9.88 9.88l-3.29-3.29m7.532 7.532l3.29 3.29M3 3l3.59 3.59m0 0A9.953 9.953 0 0112 5c4.478 0 8.268 2.943 9.543 7a10.025 10.025 0 01-4.132 5.411m0 0L21 21"/>';
                                        } else {
                                            passwordInput.type = 'password';
                                            eyeIcon.innerHTML = '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/>';
                                        }
                                    }
                                </script>

                                <input type="submit" value="Log In"
                                    class="w-full bg-slate-900 text-white font-medium py-2.5 rounded-lg hover:bg-slate-800 cursor-pointer transition shadow-sm hover:shadow-md">
                            </form>

                            <div class="flex justify-between items-center w-full mt-6">
                                <div class="text-sm">
                                    <a href="#" onclick="showAdminCredentials(event)"
                                       class="text-emerald-600 hover:text-emerald-700 font-medium hover:underline underline-offset-2 text-[13px]">Login as admin / demo user</a>
                                </div>
                                <div class="text-sm">
                                    <span class="text-gray-500">New?</span>
                                    <a href="register.jsp"
                                       class="text-emerald-600 hover:text-emerald-700 font-medium ml-1 hover:underline underline-offset-2">Create account</a>
                                </div>
                            </div>

        </div>

        <!-- Admin Credentials Popup -->
        <div id="adminPopup" class="fixed inset-0 flex items-center justify-center z-50 hidden opacity-0 transition-opacity duration-300">
            <div class="absolute inset-0 bg-slate-900/40 backdrop-blur-sm" onclick="closeAdminPopup()"></div>
            <div class="relative bg-white p-6 rounded-2xl shadow-2xl border border-slate-200 max-w-xs w-full transform transition-all scale-95 duration-300" id="adminPopupContent">
                <div class="flex items-center gap-3 mb-4">
                    <div class="bg-emerald-100 p-2 rounded-lg">
                        <svg class="w-6 h-6 text-emerald-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"/>
                        </svg>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900">Demo Credentials</h3>
                </div>
                <div class="space-y-4">
                    <div>
                        <p class="text-xs text-slate-500 font-bold tracking-wider mb-2">ADMIN USER</p>
                        <div class="grid grid-cols-2 gap-2">
                            <div class="bg-slate-50 p-2 rounded-lg border border-slate-100">
                                <p class="text-[10px] text-slate-400 uppercase font-bold mb-1">Username</p>
                                <p class="text-sm text-slate-900 font-mono font-medium select-all">admin</p>
                            </div>
                            <div class="bg-slate-50 p-2 rounded-lg border border-slate-100">
                                <p class="text-[10px] text-slate-400 uppercase font-bold mb-1">Password</p>
                                <p class="text-sm text-slate-900 font-mono font-medium select-all">admin123</p>
                            </div>
                        </div>
                    </div>
                    <div>
                        <p class="text-xs text-slate-500 font-bold tracking-wider mb-2">DEMO STUDENT</p>
                        <div class="grid grid-cols-2 gap-2">
                            <div class="bg-slate-50 p-2 rounded-lg border border-slate-100">
                                <p class="text-[10px] text-slate-400 uppercase font-bold mb-1">Username</p>
                                <p class="text-sm text-slate-900 font-mono font-medium select-all">ali</p>
                            </div>
                            <div class="bg-slate-50 p-2 rounded-lg border border-slate-100">
                                <p class="text-[10px] text-slate-400 uppercase font-bold mb-1">Password</p>
                                <p class="text-sm text-slate-900 font-mono font-medium select-all">ali123</p>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="mt-5 text-center">
                    <div class="text-[10px] text-gray-400 uppercase tracking-widest animate-pulse font-bold">Closing in <span id="popupTimer">5</span>s</div>
                </div>
            </div>
        </div>

        <script>
            function showAdminCredentials(event) {
                if (event) event.preventDefault();
                const popup = document.getElementById('adminPopup');
                const content = document.getElementById('adminPopupContent');
                const timerSpan = document.getElementById('popupTimer');
                
                popup.classList.remove('hidden');
                setTimeout(() => {
                    popup.classList.add('opacity-100');
                    content.classList.remove('scale-95');
                    content.classList.add('scale-100');
                }, 10);

                let seconds = 5;
                timerSpan.textContent = seconds;
                
                const interval = setInterval(() => {
                    seconds--;
                    if (seconds >= 0) {
                        timerSpan.textContent = seconds;
                    }
                    if (seconds <= 0) {
                        clearInterval(interval);
                        closeAdminPopup();
                    }
                }, 1000);
                
                // Store interval on window to clear if closed manually
                window.adminPopupInterval = interval;
            }

            function closeAdminPopup() {
                const popup = document.getElementById('adminPopup');
                const content = document.getElementById('adminPopupContent');
                
                if (window.adminPopupInterval) {
                    clearInterval(window.adminPopupInterval);
                }
                
                popup.classList.remove('opacity-100');
                content.classList.remove('scale-100');
                content.classList.add('scale-95');
                
                setTimeout(() => {
                    popup.classList.add('hidden');
                }, 300);
            }
        </script>

    </body>

    </html>
