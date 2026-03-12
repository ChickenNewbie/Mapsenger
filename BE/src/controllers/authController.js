import authModel from '../models/authModels.js';
import jwt from 'jsonwebtoken';
import bcrypt from 'bcryptjs';

export const register = async (req,res)=>{
    try{
        const {username,email,password,full_name} = req.body;

        const checkEmail = await authModel.findByEmail(email);
        if(checkEmail){
            return res.status(400).json({message:'Email đã tồn tại'});
        }

        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password,salt);

        const newUserId = await authModel.createUser(username,email,hashedPassword,full_name);
        res.status(201).json({
            message:'Đăng ký thành công',
            userId: newUserId
        });
    }catch(err){
        console.error('Lỗi đăng ký:', err.message);
        res.status(500).json({message:'Lỗi máy chủ'});
    }
};

export const login = async (req,res)=>{
    try{
        const {email,password} = req.body;

        const user = await authModel.findByEmail(email);
        if(!user){
            return res.status(401).json({message:'Email không tồn tại'});
        }

        const isMatch = await bcrypt.compare(password,user.password);
        if(!isMatch){
            return res.status(401).json({message:'Mật khẩu không đúng'});
        }

        const token = jwt.sign(
            { id:user.id, email: user.email },
            process.env.JWT_SECRET || 'mapsenger_secret_key',
            {expiresIn: '7h'}
        );
        res.status(200).json({
            message:'Đăng nhập thành công',
            token: token,
            user: {
                id: user.id,
                username: user.username,
                email: user.email
            }

        });
    }catch(err){
        console.error('Lỗi đăng nhập:', err.message);
        res.status(500).json({message:'Lỗi máy chủ'});
    }
}