import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { LayoutDashboard, Lock, User } from 'lucide-react';
import styles from './Login.module.css';

const Login: React.FC = () => {
    const navigate = useNavigate();
    const [isLoading, setIsLoading] = useState(false);

    const handleLogin = (e: React.FormEvent) => {
        e.preventDefault();
        setIsLoading(true);

        // Simulate API call
        setTimeout(() => {
            setIsLoading(false);
            navigate('/dashboard');
        }, 1500);
    };

    return (
        <div className={styles.container}>
            <div className={styles.glassPanel}>
                <div className={styles.header}>
                    <div className={styles.logo}>
                        <LayoutDashboard size={32} strokeWidth={1.5} />
                    </div>
                    <h1>Branch Management</h1>
                    <p>Enterprise Network Planning</p>
                </div>

                <form onSubmit={handleLogin} className={styles.form}>
                    <div className={styles.inputGroup}>
                        <div className={styles.icon}>
                            <User size={18} />
                        </div>
                        <input
                            type="text"
                            placeholder="Username"
                            className={styles.input}
                            defaultValue="admin"
                        />
                    </div>

                    <div className={styles.inputGroup}>
                        <div className={styles.icon}>
                            <Lock size={18} />
                        </div>
                        <input
                            type="password"
                            placeholder="Password"
                            className={styles.input}
                            defaultValue="password"
                        />
                    </div>

                    <button type="submit" className={styles.button} disabled={isLoading}>
                        {isLoading ? 'Authenticating...' : 'Access Dashboard'}
                    </button>
                </form>

                <div className={styles.footer}>
                    <p>Restricted Access System</p>
                </div>
            </div>
        </div>
    );
};

export default Login;
