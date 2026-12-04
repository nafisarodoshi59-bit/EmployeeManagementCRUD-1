using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;

namespace EmployeeManagementCRUD
{
    public class UserRepository
    {
        private readonly string connectionString =
            ConfigurationManager.ConnectionStrings["EmployeeDb"].ConnectionString;

        public bool Register(string username, string password)
        {
            const string sql = @"
                INSERT INTO dbo.AppUsers (Username, PasswordHash, PasswordSalt, CreatedAt)
                VALUES (@username, @hash, @salt, GETDATE());";

            byte[] salt = new byte[16];
            using (RandomNumberGenerator rng = RandomNumberGenerator.Create())
                rng.GetBytes(salt);

            byte[] hash = CreateHash(password, salt);

            using (SqlConnection connection = new SqlConnection(connectionString))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                command.Parameters.Add("@username", SqlDbType.NVarChar, 50).Value = username.Trim();
                command.Parameters.Add("@hash", SqlDbType.VarBinary, 32).Value = hash;
                command.Parameters.Add("@salt", SqlDbType.VarBinary, 16).Value = salt;
                connection.Open();
                return command.ExecuteNonQuery() == 1;
            }
        }

        public bool Login(string username, string password)
        {
            const string sql = "SELECT PasswordHash, PasswordSalt FROM dbo.AppUsers WHERE Username = @username;";
            using (SqlConnection connection = new SqlConnection(connectionString))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                command.Parameters.Add("@username", SqlDbType.NVarChar, 50).Value = username.Trim();
                connection.Open();
                using (SqlDataReader reader = command.ExecuteReader(CommandBehavior.SingleRow))
                {
                    if (!reader.Read()) return false;
                    byte[] storedHash = (byte[])reader["PasswordHash"];
                    byte[] salt = (byte[])reader["PasswordSalt"];
                    byte[] enteredHash = CreateHash(password, salt);
                    return SlowEquals(storedHash, enteredHash);
                }
            }
        }

        private static byte[] CreateHash(string password, byte[] salt)
        {
            using (var derive = new Rfc2898DeriveBytes(password, salt, 100000, HashAlgorithmName.SHA256))
                return derive.GetBytes(32);
        }

        private static bool SlowEquals(byte[] a, byte[] b)
        {
            if (a == null || b == null || a.Length != b.Length) return false;
            int difference = 0;
            for (int i = 0; i < a.Length; i++) difference |= a[i] ^ b[i];
            return difference == 0;
        }
    }
}
