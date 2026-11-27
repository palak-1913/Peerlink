import os

class Config:
    BASE_DIR = os.path.abspath(os.path.dirname(__file__))
    
    # DB Type: 'sqlite' or 'mysql'
    DB_TYPE = os.getenv('DB_TYPE', 'sqlite').lower()
    
    # SQLite settings
    SQLITE_PATH = os.path.join(BASE_DIR, 'campus_mentor.db')
    
    # MySQL settings (defaults for local development)
    MYSQL_HOST = os.getenv('MYSQL_HOST', 'localhost')
    MYSQL_PORT = int(os.getenv('MYSQL_PORT', 3306))
    MYSQL_USER = os.getenv('MYSQL_USER', 'root')
    MYSQL_PASSWORD = os.getenv('MYSQL_PASSWORD', 'root')
    MYSQL_DB = os.getenv('MYSQL_DB', 'campus_mentor')
    
    SECRET_KEY = os.getenv('SECRET_KEY', 'campus_mentor_pbl_secret_key_2026')
    DEBUG = True

