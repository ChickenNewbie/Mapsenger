import pool from  '../config/db.js';

export default class authModel {
    static async findByEmail(email){
       const [rows]= await pool.execute(
        'SELECT * FROM `users` WHERE email = ?',[email]
       ) ;
         return rows[0]??null;
    }
    static async createUser(username,email,hashedPassword,full_name){
        const [result] = await pool.execute(
            'INSERT INTO `users` (username, email, password, full_name) VALUES (?, ?, ?, ?)',
            [username, email, hashedPassword, full_name]
        );
        return result.insertId;
    }
}